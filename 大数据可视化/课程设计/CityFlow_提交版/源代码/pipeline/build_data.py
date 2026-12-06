# -*- coding: utf-8 -*-
"""
CityFlow data pipeline
======================
Processes the raw Citi Bike trips (2019 full year + 2023 May), NYC subway
entrances and borough boundaries into compact JSON aggregates consumed by the
web client.

The pipeline is intentionally dependency-light: pandas + numpy only.  The raw
2019 file has ~20M rows and is processed in chunks so memory stays bounded.

Usage
-----
    python pipeline/build_data.py            # full build
    python pipeline/build_data.py --sample   # quick smoke test (2 chunks)
"""
from __future__ import annotations

import json
import math
import os
import struct
import sys
import time
from collections import defaultdict

import numpy as np
import pandas as pd

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW = os.path.join(ROOT, "data", "raw")
OUT = os.path.join(ROOT, "web", "public", "data")
SAMPLE = "--sample" in sys.argv

os.makedirs(OUT, exist_ok=True)

PERIOD_LABELS = ["night", "am", "midday", "pm", "evening"]
PERIOD_CN = ["夜间 0-7", "早高峰 7-10", "午间 10-16", "晚高峰 16-20", "晚间 20-24"]
YEAR_INDEX = {"2019": 0, "2023": 1}
USER_INDEX = {"member": 0, "casual": 1}


def log(*args):
    print(f"[{time.strftime('%H:%M:%S')}]", *args, flush=True)


# ---------------------------------------------------------------------------
# Geometry helpers
# ---------------------------------------------------------------------------
def read_shapefile_polygons(shp_path: str, dbf_path: str):
    """Minimal .shp + .dbf reader for polygon shapefiles (no external deps)."""
    shp = open(shp_path, "rb").read()
    dbf = open(dbf_path, "rb").read()

    nrec = struct.unpack("<I", dbf[4:8])[0]
    hlen = struct.unpack("<H", dbf[8:10])[0]
    rlen = struct.unpack("<H", dbf[10:12])[0]

    fields = []
    off = 32
    while off < hlen - 1:
        fd = dbf[off : off + 32]
        if fd[0] == 0x0D:
            break
        name = fd[:11].split(b"\x00")[0].decode("latin1")
        typ = chr(fd[11])
        ln = fd[16]
        fields.append((name, typ, ln))
        off += 32

    records = []
    for i in range(nrec):
        rec = dbf[hlen + i * rlen : hlen + (i + 1) * rlen]
        pos = 1
        row = {}
        for name, typ, ln in fields:
            raw = rec[pos : pos + ln]
            pos += ln
            row[name] = raw.decode("latin1", "replace").strip()
        records.append(row)

    polygons = []
    off = 100
    idx = 0
    while off < len(shp):
        _rec_num, content_len = struct.unpack(">ii", shp[off : off + 8])
        content = shp[off + 8 : off + 8 + content_len * 2]
        off += 8 + content_len * 2
        if len(content) < 44:
            break
        shape_type = struct.unpack("<i", content[:4])[0]
        if shape_type == 0:
            continue
        num_parts, num_points = struct.unpack("<ii", content[36:44])
        parts = list(struct.unpack("<%di" % num_parts, content[44 : 44 + 4 * num_parts]))
        pts_off = 44 + 4 * num_parts
        coords = struct.unpack("<%dd" % (2 * num_points), content[pts_off : pts_off + 16 * num_points])
        rings = []
        for p in range(num_parts):
            start = parts[p]
            end = parts[p + 1] if p + 1 < num_parts else num_points
            ring = [(coords[2 * i], coords[2 * i + 1]) for i in range(start, end)]
            if len(ring) >= 3:
                rings.append(ring)
        name = records[idx].get("boro_name") or records[idx].get("BoroName") or f"Borough {idx+1}"
        polygons.append({"name": name, "rings": rings})
        idx += 1
    return polygons


def simplify_ring(points, tol=0.00025):
    """Douglas-Peucker simplification in lng/lat space (handles closed rings)."""
    if len(points) < 4:
        return points
    pts = list(points)
    closed = len(pts) > 1 and pts[0] == pts[-1]
    if closed:
        pts = pts[:-1]
    if len(pts) < 3:
        return list(points)
    keep = [False] * len(pts)
    keep[0] = keep[-1] = True
    stack = [(0, len(pts) - 1)]
    while stack:
        a, b = stack.pop()
        if b <= a + 1:
            continue
        x1, y1 = pts[a]
        x2, y2 = pts[b]
        dx, dy = x2 - x1, y2 - y1
        norm = math.hypot(dx, dy)
        if norm < 1e-12:
            continue
        best_d, best_i = -1.0, -1
        for i in range(a + 1, b):
            px, py = pts[i]
            d = abs(dy * (px - x1) - dx * (py - y1)) / norm
            if d > best_d:
                best_d, best_i = d, i
        if best_d > tol and best_i > 0:
            keep[best_i] = True
            stack.append((a, best_i))
            stack.append((best_i, b))
    out = [p for p, k in zip(pts, keep) if k]
    if closed:
        out.append(out[0])
    return out


def points_in_rings(xs: np.ndarray, ys: np.ndarray, rings) -> np.ndarray:
    """Even-odd ray casting, vectorised over points and looped over edges."""
    inside = np.zeros(len(xs), dtype=bool)
    for ring in rings:
        r = np.asarray(ring, dtype=float)
        if len(r) < 3:
            continue
        x1 = r[:, 0]
        y1 = r[:, 1]
        x2 = np.roll(x1, -1)
        y2 = np.roll(y1, -1)
        for i in range(len(r)):
            # skip horizontal edges
            if y1[i] == y2[i]:
                continue
            cond = ((y1[i] > ys) != (y2[i] > ys)) & (
                xs < (x2[i] - x1[i]) * (ys - y1[i]) / (y2[i] - y1[i]) + x1[i]
            )
            inside ^= cond
    return inside


def haversine_matrix(lat1, lng1, lat2, lng2):
    """Return distance matrix in metres (len(lat1) x len(lat2))."""
    r = 6371000.0
    p1 = np.radians(np.asarray(lat1, dtype=float))[:, None]
    p2 = np.radians(np.asarray(lat2, dtype=float))[None, :]
    dp = p2 - p1
    dl = np.radians(np.asarray(lng2, dtype=float))[None, :] - np.radians(
        np.asarray(lng1, dtype=float)
    )[:, None]
    a = np.sin(dp / 2) ** 2 + np.cos(p1) * np.cos(p2) * np.sin(dl / 2) ** 2
    return 2 * r * np.arcsin(np.sqrt(np.clip(a, 0, 1)))


# --- hex grid (flat-top axial) ---------------------------------------------
HEX_LAT0 = math.radians(40.73)
HEX_R = 6371000.0
HEX_COS = math.cos(HEX_LAT0)


def project(lat, lng):
    x = HEX_R * np.radians(np.asarray(lng, dtype=float)) * HEX_COS
    y = HEX_R * np.radians(np.asarray(lat, dtype=float))
    return x, y


def unproject(x, y):
    lng = np.degrees(np.asarray(x) / (HEX_R * HEX_COS))
    lat = np.degrees(np.asarray(y) / HEX_R)
    return lat, lng


def hex_round(q, r):
    # cube coordinates for flat-top
    x = q
    z = r
    y = -x - z
    rx, ry, rz = round(x), round(y), round(z)
    dx, dy, dz = abs(rx - x), abs(ry - y), abs(rz - z)
    if dx > dy and dx > dz:
        rx = -ry - rz
    elif dy > dz:
        ry = -rx - rz
    else:
        rz = -rx - ry
    return int(rx), int(rz)


def hex_cell(lat, lng, size):
    x, y = project(lat, lng)
    q = (2.0 / 3.0 * x) / size
    r = (-1.0 / 3.0 * x + math.sqrt(3) / 3.0 * y) / size
    q, r = hex_round(q, r)
    return q, r


def hex_center(q, r, size):
    x = size * 1.5 * q
    y = size * math.sqrt(3) * (r + q / 2.0)
    return x, y


def hex_polygon(q, r, size):
    x, y = hex_center(q, r, size)
    pts = []
    for i in range(6):
        a = math.radians(60 * i)
        pts.append((x + size * math.cos(a), y + size * math.sin(a)))
    lat, lng = unproject([p[0] for p in pts], [p[1] for p in pts])
    return [[round(float(lo), 6), round(float(la), 6)] for la, lo in zip(lat, lng)]


# ---------------------------------------------------------------------------
# Stations
# ---------------------------------------------------------------------------
def load_2019_stations():
    p = os.path.join(RAW, "2019", "stations.csv")
    df = pd.read_csv(p, dtype={0: str})
    df.columns = ["id", "name", "lng", "lat"]
    df["id"] = df["id"].astype(str).str.replace(r"\.0$", "", regex=True)
    df["lat"] = pd.to_numeric(df["lat"], errors="coerce")
    df["lng"] = pd.to_numeric(df["lng"], errors="coerce")
    return df.dropna(subset=["lat", "lng"]).drop_duplicates("id")


def load_2023_stations():
    p = os.path.join(RAW, "202305", "202305-citibike-tripdata.csv")
    cols = [
        "start_station_id",
        "start_station_name",
        "start_lat",
        "start_lng",
        "end_station_id",
        "end_station_name",
        "end_lat",
        "end_lng",
    ]
    df = pd.read_csv(p, usecols=cols, dtype={"start_station_id": str, "end_station_id": str})
    st = pd.concat(
        [
            df[cols[:4]].rename(
                columns={"start_station_id": "id", "start_station_name": "name", "start_lat": "lat", "start_lng": "lng"}
            ),
            df[cols[4:]].rename(
                columns={"end_station_id": "id", "end_station_name": "name", "end_lat": "lat", "end_lng": "lng"}
            ),
        ],
        ignore_index=True,
    )
    st = st.dropna(subset=["id", "lat", "lng"])
    st = st[
        (st["lat"].between(40.55, 40.95))
        & (st["lng"].between(-74.05, -73.70))
        & (~st["id"].astype(str).str.match(r"^(JC|HB|SYS)"))
        & (~st["name"].astype(str).str.contains("Lab|Shop|Warehouse|Test", case=False, na=False))
    ]
    g = (
        st.groupby("id", as_index=False)
        .agg(name=("name", "first"), lat=("lat", "median"), lng=("lng", "median"))
        .reset_index(drop=True)
    )
    return g


def build_canonical(a: pd.DataFrame, b: pd.DataFrame):
    """One-to-one match of 2019 stations to 2023 stations by distance (<150 m)."""
    D = haversine_matrix(a["lat"].values, a["lng"].values, b["lat"].values, b["lng"].values)
    ii, jj = np.where(D < 150)
    pairs = sorted((D[i, j], int(i), int(j)) for i, j in zip(ii, jj))
    used_a, used_b = set(), set()
    a2b = {}
    for d, i, j in pairs:
        if i in used_a or j in used_b:
            continue
        used_a.add(i)
        used_b.add(j)
        a2b[a.iloc[i]["id"]] = b.iloc[j]["id"]

    canon = []
    matched_b = set(a2b.values())
    # 2023 stations (preferred canonical ids)
    for _, row in b.iterrows():
        canon.append(
            {
                "id": str(row["id"]),
                "name": str(row["name"]),
                "lat": float(row["lat"]),
                "lng": float(row["lng"]),
                "firstYear": 2019 if str(row["id"]) in matched_b else 2023,
            }
        )
    # 2019-only stations
    for _, row in a.iterrows():
        if str(row["id"]) in a2b:
            continue
        canon.append(
            {
                "id": "old:" + str(row["id"]),
                "name": str(row["name"]),
                "lat": float(row["lat"]),
                "lng": float(row["lng"]),
                "firstYear": 2019,
            }
        )

    map19 = {str(k): str(v) for k, v in a2b.items()}
    for _, row in a.iterrows():
        map19.setdefault(str(row["id"]), "old:" + str(row["id"]))
    map23 = {str(x): str(x) for x in b["id"]}
    return pd.DataFrame(canon), map19, map23


# ---------------------------------------------------------------------------
# Subway & boroughs
# ---------------------------------------------------------------------------
def load_subway():
    p = os.path.join(RAW, "subway", "NYC_Transit_Subway_Entrance_And_Exit_Data.csv")
    df = pd.read_csv(p, encoding="utf-8-sig")
    df.columns = [c.strip() for c in df.columns]
    df = df.dropna(subset=["Entrance Latitude", "Entrance Longitude"])
    df["lat"] = pd.to_numeric(df["Entrance Latitude"], errors="coerce")
    df["lng"] = pd.to_numeric(df["Entrance Longitude"], errors="coerce")
    df = df.dropna(subset=["lat", "lng"])
    df = df[(df["lat"].between(40.55, 40.95)) & (df["lng"].between(-74.05, -73.70))]
    df["name"] = df["Station Name"].astype(str).str.strip()
    route_cols = [f"Route{i}" for i in range(1, 12)]
    for c in route_cols:
        if c not in df.columns:
            df[c] = ""
    df["lines"] = df[route_cols].apply(
        lambda r: " ".join(sorted({str(x).strip() for x in r if str(x).strip() not in ("", "nan")})), axis=1
    )
    df["key"] = df["lat"].round(5).astype(str) + "," + df["lng"].round(5).astype(str)
    out = df.groupby("key", as_index=False).agg(
        name=("name", "first"), lat=("lat", "median"), lng=("lng", "median"), lines=("lines", "first")
    )
    return out


def assign_boroughs(stations: pd.DataFrame, polygons):
    xs = stations["lng"].values
    ys = stations["lat"].values
    labels = np.array(["Other"] * len(stations), dtype=object)
    for poly in polygons:
        mask = points_in_rings(xs, ys, poly["rings"])
        labels[mask & (labels == "Other")] = poly["name"]
    return labels


# ---------------------------------------------------------------------------
# Trip processing
# ---------------------------------------------------------------------------
def period_of_hour(h):
    if h < 7:
        return 0
    if h < 10:
        return 1
    if h < 16:
        return 2
    if h < 20:
        return 3
    return 4


def empty_acc():
    return {
        "monthly": [],
        "daily": [],
        "may_start": [],
        "may_end": [],
        "may_hour": [],
        "may_flow": [],
        "may_heat": [],
        "may_dur": [],
        "may_near": 0,
        "may_total": 0,
        "total": 0,
    }


def process_2019(map19, near_map, chunks=None):
    p = os.path.join(RAW, "2019", "2019_citibike.csv")
    acc = empty_acc()
    reader = pd.read_csv(
        p,
        usecols=["Start Time", "Stop Time", "Start Station ID", "End Station ID", "User Type"],
        dtype={"Start Station ID": str, "End Station ID": str},
        chunksize=1_500_000,
        low_memory=False,
    )
    for ci, df in enumerate(reader):
        if chunks is not None and ci >= chunks:
            break
        t0 = time.time()
        start = pd.to_datetime(df["Start Time"], format="%Y-%m-%d %H:%M:%S.%f", errors="coerce")
        stop = pd.to_datetime(df["Stop Time"], format="%Y-%m-%d %H:%M:%S.%f", errors="coerce")
        dur = (stop - start).dt.total_seconds() / 60.0
        ok = start.notna() & stop.notna() & dur.between(1, 180)
        df = df.loc[ok].copy()
        start = start.loc[ok]
        dur = dur.loc[ok]
        df["month"] = start.dt.month.astype("int8")
        df["day"] = start.dt.day.astype("int8")
        df["hour"] = start.dt.hour.astype("int8")
        df["dow"] = start.dt.dayofweek.astype("int8")
        df["user"] = np.where(pd.to_numeric(df["User Type"], errors="coerce").fillna(0) == 1, "member", "casual")
        df["period"] = df["hour"].map(period_of_hour).astype("int8")
        df["o"] = df["Start Station ID"].map(map19)
        df["d"] = df["End Station ID"].map(map19)
        df["duration"] = dur.values
        df["near"] = (
            df["o"].map(near_map).fillna(False).astype(bool)
            | df["d"].map(near_map).fillna(False).astype(bool)
        )

        acc["total"] += len(df)
        acc["monthly"].append(df.groupby(["month", "user"], observed=True).size())
        acc["daily"].append(df.groupby(["month", "day", "user"], observed=True).size())

        may = df[df["month"] == 5]
        acc["may_total"] += len(may)
        acc["may_near"] += int(may["near"].sum())
        acc["may_start"].append(may.groupby(["o", "user", "period"], observed=True).size())
        acc["may_end"].append(may.groupby(["d", "user", "period"], observed=True).size())
        acc["may_hour"].append(may.groupby(["o", "hour"], observed=True).size())
        acc["may_heat"].append(may.groupby(["user", "dow", "hour"], observed=True).size())
        acc["may_dur"].append(
            may.groupby("o", observed=True).agg(cnt=("duration", "size"), dur=("duration", "sum"))
        )
        acc["may_flow"].append(
            may.dropna(subset=["o", "d"]).groupby(["o", "d", "user"], observed=True).agg(
                cnt=("duration", "size"), dur=("duration", "sum")
            )
        )
        log(f"2019 chunk {ci+1}: {len(df):,} rows, {time.time()-t0:.1f}s, total {acc['total']:,}")
    return acc


def process_2023(map23, near_map, chunks=None):
    p = os.path.join(RAW, "202305", "202305-citibike-tripdata.csv")
    acc = empty_acc()
    reader = pd.read_csv(
        p,
        usecols=[
            "started_at",
            "ended_at",
            "start_station_id",
            "end_station_id",
            "member_casual",
        ],
        dtype={"start_station_id": str, "end_station_id": str},
        chunksize=1_500_000,
        low_memory=False,
    )
    for ci, df in enumerate(reader):
        if chunks is not None and ci >= chunks:
            break
        t0 = time.time()
        start = pd.to_datetime(df["started_at"], errors="coerce")
        stop = pd.to_datetime(df["ended_at"], errors="coerce")
        dur = (stop - start).dt.total_seconds() / 60.0
        ok = start.notna() & stop.notna() & dur.between(1, 180)
        df = df.loc[ok].copy()
        start = start.loc[ok]
        dur = dur.loc[ok]
        df["month"] = start.dt.month.astype("int8")
        df["day"] = start.dt.day.astype("int8")
        df["hour"] = start.dt.hour.astype("int8")
        df["dow"] = start.dt.dayofweek.astype("int8")
        df["user"] = np.where(df["member_casual"].astype(str).str.lower() == "member", "member", "casual")
        df["period"] = df["hour"].map(period_of_hour).astype("int8")
        df["o"] = df["start_station_id"].map(map23)
        df["d"] = df["end_station_id"].map(map23)
        df["near"] = df["o"].map(near_map).fillna(False) | df["d"].map(near_map).fillna(False)
        df["duration"] = dur.values

        acc["total"] += len(df)
        acc["monthly"].append(df.groupby(["month", "user"], observed=True).size())
        acc["daily"].append(df.groupby(["month", "day", "user"], observed=True).size())
        acc["may_total"] += len(df)
        acc["may_near"] += int(df["near"].sum())
        acc["may_start"].append(df.groupby(["o", "user", "period"], observed=True).size())
        acc["may_end"].append(df.groupby(["d", "user", "period"], observed=True).size())
        acc["may_hour"].append(df.groupby(["o", "hour"], observed=True).size())
        acc["may_heat"].append(df.groupby(["user", "dow", "hour"], observed=True).size())
        acc["may_dur"].append(df.groupby("o", observed=True).agg(cnt=("duration", "size"), dur=("duration", "sum")))
        acc["may_flow"].append(
            df.dropna(subset=["o", "d"]).groupby(["o", "d", "user"], observed=True).agg(
                cnt=("duration", "size"), dur=("duration", "sum")
            )
        )
        log(f"2023 chunk {ci+1}: {len(df):,} rows, {time.time()-t0:.1f}s, total {acc['total']:,}")
    return acc


def combine(series_list, keys):
    if not series_list:
        return pd.DataFrame(columns=keys + ["n"]).set_index(keys)
    s = pd.concat(series_list)
    return s.groupby(level=list(range(len(keys))), observed=True).sum()


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
def main():
    t_start = time.time()
    log("loading stations")
    a = load_2019_stations()
    b = load_2023_stations()
    log(f"2019 stations={len(a):,}  2023 stations={len(b):,}")
    canon, map19, map23 = build_canonical(a, b)
    log(f"canonical stations={len(canon):,}  matched 2019 ids={len([k for k,v in map19.items() if not v.startswith('old:')]):,}")

    log("loading subway + boroughs")
    subway = load_subway()
    polygons = read_shapefile_polygons(
        os.path.join(RAW, "boroughs", "geo_export_87071461-9196-46f3-8d1b-52fed88fb835.shp"),
        os.path.join(RAW, "boroughs", "geo_export_87071461-9196-46f3-8d1b-52fed88fb835.dbf"),
    )
    log(f"subway entrances={len(subway):,}  boroughs={[p['name'] for p in polygons]}")

    # nearest subway entrance for each canonical station
    dist = haversine_matrix(canon["lat"].values, canon["lng"].values, subway["lat"].values, subway["lng"].values)
    nearest = dist.min(axis=1)
    canon["distSubway"] = np.round(nearest, 1)
    canon["nearSubway"] = nearest <= 300
    near_map = dict(zip(canon["id"], canon["nearSubway"]))
    canon["borough"] = assign_boroughs(canon, polygons)
    log(f"near-subway stations={int(canon['nearSubway'].sum()):,}")

    log("processing 2019 trips")
    acc19 = process_2019(map19, near_map, chunks=2 if SAMPLE else None)
    log("processing 2023 trips")
    acc23 = process_2023(map23, near_map, chunks=1 if SAMPLE else None)

    # --- station matrix -----------------------------------------------------
    all_ids = canon["id"].tolist()
    idx = {sid: i for i, sid in enumerate(all_ids)}
    V = np.zeros((len(all_ids), 20), dtype=np.float64)  # year x user x period
    starts24 = np.zeros((len(all_ids), 2, 24), dtype=np.float64)

    for year, acc in ((2019, acc19), (2023, acc23)):
        yi = YEAR_INDEX[str(year)]
        for which in ("start", "end"):
            key = f"may_{which}"
            s = combine(acc[key], ["id", "user", "period"])
            for (sid, user, period), n in s.items():
                if sid in idx and user in USER_INDEX:
                    V[idx[sid], (yi * 2 + USER_INDEX[user]) * 5 + int(period)] += float(n)
        h = combine(acc["may_hour"], ["id", "hour"])
        for (sid, hour), n in h.items():
            if sid in idx:
                starts24[idx[sid], yi, int(hour)] += float(n)

    # duration per station (May, all users)
    dur_stat = {}
    for year, acc in ((2019, acc19), (2023, acc23)):
        d = combine_duration(acc["may_dur"])
        dur_stat[str(year)] = d

    # flows
    flow_frames = []
    for year, acc in ((2019, acc19), (2023, acc23)):
        f = combine_flow(acc["may_flow"])
        if len(f):
            f["year"] = int(year)
            flow_frames.append(f)
    flows = pd.concat(flow_frames, ignore_index=True) if flow_frames else pd.DataFrame()
    if len(flows):
        flows = flows.groupby(["o", "d", "year"], as_index=False).agg(
            cnt=("cnt", "sum"), dur=("dur", "sum")
        )

    # --- station export -----------------------------------------------------
    log("building station export")
    coord = canon.set_index("id")
    member = np.zeros((len(all_ids), 2))
    total_act = np.zeros((len(all_ids), 2))
    for yi, year in enumerate((2019, 2023)):
        base = yi * 2 * 5
        member[:, yi] = V[:, base : base + 5].sum(axis=1)
        casual = V[:, base + 5 : base + 10].sum(axis=1)
        total_act[:, yi] = member[:, yi] + casual

    # top destinations from flows
    top_dest = defaultdict(list)
    if len(flows):
        # efficient top-5 per origin
        fsum = flows.groupby(["o", "d"], as_index=False)["cnt"].sum()
        fsum = fsum[fsum["o"] != fsum["d"]]
        fsum = fsum.sort_values(["o", "cnt"], ascending=[True, False])
        for o, g in fsum.groupby("o", sort=False):
            top_dest[o] = [
                {"id": str(r.d), "name": str(coord.loc[r.d, "name"]) if r.d in coord.index else str(r.d), "count": int(r.cnt)}
                for r in g.head(5).itertuples()
            ]

    # duration averages
    avg_dur = np.zeros(len(all_ids))
    dur_cnt = np.zeros(len(all_ids))
    for yi, year in enumerate((2019, 2023)):
        d = dur_stat.get(str(year))
        if d is None or not len(d):
            continue
        for sid, row in d.iterrows():
            if sid in idx:
                avg_dur[idx[sid]] += float(row["dur"])
                dur_cnt[idx[sid]] += float(row["cnt"])
    with np.errstate(invalid="ignore", divide="ignore"):
        avg_dur = np.where(dur_cnt > 0, avg_dur / dur_cnt, 0)

    station_rows = []
    for sid in all_ids:
        i = idx[sid]
        row = coord.loc[sid]
        m19, m23 = member[i, 0], member[i, 1]
        c19, c23 = total_act[i, 0] - m19, total_act[i, 1] - m23
        station_rows.append(
            {
                "id": sid,
                "name": str(row["name"]),
                "lat": round(float(row["lat"]), 6),
                "lng": round(float(row["lng"]), 6),
                "borough": str(row["borough"]),
                "distSubway": float(row["distSubway"]),
                "nearSubway": bool(row["nearSubway"]),
                "total": int(total_act[i].sum()),
                "v": [int(round(x)) for x in V[i].tolist()],
                "profile": [
                    [int(round(x)) for x in starts24[i, 0].tolist()],
                    [int(round(x)) for x in starts24[i, 1].tolist()],
                ],
                "memberRatio": [
                    round(float(m19 / total_act[i, 0]), 4) if total_act[i, 0] else 0,
                    round(float(m23 / total_act[i, 1]), 4) if total_act[i, 1] else 0,
                ],
                "avgDuration": round(float(avg_dur[i]), 1),
                "topDest": top_dest.get(sid, []),
                "firstYear": int(row["firstYear"]),
            }
        )

    # --- clusters -----------------------------------------------------------
    log("clustering stations")
    feats = []
    valid = []
    for i, s in enumerate(station_rows):
        tot = s["total"]
        if tot < 30:
            continue
        m19 = s["memberRatio"][0] if s["v"] and sum(s["v"][:10]) else s["memberRatio"][1]
        near = 1.0 if s["nearSubway"] else 0.0
        peak = int(np.argmax(np.array(s["profile"][1]) + np.array(s["profile"][0]) + 1))
        feats.append([m19, near, s["avgDuration"] / 60.0, math.sin(2 * math.pi * peak / 24), math.cos(2 * math.pi * peak / 24)])
        valid.append(i)
    if len(feats) >= 8:
        X = np.array(feats, dtype=float)
        X = (X - X.mean(0)) / (X.std(0) + 1e-9)
        labels, centers = kmeans(X, 4)
        # name clusters by centroid characteristics (in original units)
        raw = np.array(feats)
        stats = []
        for k in range(4):
            m = labels == k
            stats.append(
                {
                    "k": k,
                    "member": float(raw[m, 0].mean()) if m.any() else 0,
                    "near": float(raw[m, 1].mean()) if m.any() else 0,
                    "peak": int(np.argmax([0])),
                    "n": int(m.sum()),
                }
            )
        # assign labels greedily
        names = {}
        remaining = set(range(4))
        commuter = max(remaining, key=lambda k: stats[k]["member"] - 0.3 * stats[k]["near"])
        names[commuter] = ("通勤型", "commuter")
        remaining.remove(commuter)
        feeder = max(remaining, key=lambda k: stats[k]["near"])
        names[feeder] = ("接驳型", "feeder")
        remaining.remove(feeder)
        leisure = max(remaining, key=lambda k: -stats[k]["member"] + (1 - stats[k]["near"]))
        names[leisure] = ("休闲型", "leisure")
        remaining.remove(leisure)
        for k in remaining:
            names[k] = ("混合型", "mixed")
        for j, i in enumerate(valid):
            station_rows[i]["cluster"] = names[int(labels[j])][1]
            station_rows[i]["clusterName"] = names[int(labels[j])][0]
    for s in station_rows:
        s.setdefault("cluster", "mixed")
        s.setdefault("clusterName", "混合型" if s["total"] >= 30 else "稀疏型")

    # --- hexes --------------------------------------------------------------
    log("building hex grids")
    hex8 = build_hex(station_rows, 700.0)
    hex9 = build_hex(station_rows, 350.0)

    # --- time series --------------------------------------------------------
    log("building time series")
    monthly19 = combine2(acc19["monthly"], ["month", "user"])
    daily19 = combine2(acc19["daily"], ["month", "day", "user"])
    daily23 = combine2(acc23["daily"], ["month", "day", "user"])
    heat19 = combine2(acc19["may_heat"], ["user", "dow", "hour"])
    heat23 = combine2(acc23["may_heat"], ["user", "dow", "hour"])

    def daily_list(s, year, only_may=False):
        rows = []
        for (m, d, u), n in s.items():
            if only_may and int(m) != 5:
                continue
            rows.append({"m": int(m), "d": int(d), "u": u, "n": int(n), "y": year})
        # pivot member/casual
        by = {}
        for r in rows:
            key = (r["m"], r["d"])
            by.setdefault(key, {"m": r["m"], "d": r["d"], "member": 0, "casual": 0})
            by[key][r["u"]] = int(r["n"])
        return [by[k] for k in sorted(by)]

    monthly_map = {}
    for (m, u), n in monthly19.items():
        monthly_map.setdefault(int(m), {"m": int(m), "member": 0, "casual": 0})[u] = int(n)
    monthly_list = [monthly_map[k] for k in sorted(monthly_map)]

    heat = [[[[0] * 24 for _ in range(7)] for _ in range(2)] for _ in range(2)]
    for yi, s in enumerate((heat19, heat23)):
        for (u, dow, hour), n in s.items():
            heat[yi][USER_INDEX[u]][int(dow)][int(hour)] = int(n)

    hourly = [[[0] * 24 for _ in range(2)] for _ in range(2)]
    for yi, s in enumerate((heat19, heat23)):
        for (u, dow, hour), n in s.items():
            hourly[yi][USER_INDEX[u]][int(hour)] += int(n)

    # borough summary
    borough_rows = []
    by_boro = defaultdict(lambda: defaultdict(int))
    for s in station_rows:
        for yi, year in enumerate((2019, 2023)):
            base = yi * 10
            for u, ui in (("member", 0), ("casual", 1)):
                n = sum(s["v"][base + ui * 5 : base + ui * 5 + 5])
                by_boro[(s["borough"], year)][u] += n
    for (b, y), d in by_boro.items():
        borough_rows.append({"b": b, "y": y, "member": d["member"], "casual": d["casual"]})

    # --- meta / insights ----------------------------------------------------
    may19 = int(acc19["may_total"])
    may23 = int(acc23["may_total"])
    growth = (may23 / may19 - 1) if may19 else 0
    member_share19 = float(member[:, 0].sum() / total_act[:, 0].sum()) if total_act[:, 0].sum() else 0
    member_share23 = float(member[:, 1].sum() / total_act[:, 1].sum()) if total_act[:, 1].sum() else 0
    feeder19 = acc19["may_near"] / acc19["may_total"] if acc19["may_total"] else 0
    feeder23 = acc23["may_near"] / acc23["may_total"] if acc23["may_total"] else 0
    peak_hour = int(np.argmax(np.array(hourly[0][0]) + np.array(hourly[0][1]) + np.array(hourly[1][0]) + np.array(hourly[1][1])))
    top = max(station_rows, key=lambda s: s["total"])
    meta = {
        "generatedAt": time.strftime("%Y-%m-%d %H:%M"),
        "sources": [
            "Citi Bike NYC trip data (2019 full year, 2023 May)",
            "MTA / NYC Transit subway entrances & exits",
            "NYC borough boundaries (Kaggle / NYC Open Data)",
        ],
        "rawRows": {"2019": int(acc19["total"]), "2023": int(acc23["total"])},
        "mayTotals": {"2019": may19, "2023": may23},
        "growth": round(float(growth), 4),
        "memberShare": {"2019": round(member_share19, 4), "2023": round(member_share23, 4)},
        "feederShare": {"2019": round(float(feeder19), 4), "2023": round(float(feeder23), 4)},
        "peakHour": peak_hour,
        "stations": {"2019": int((total_act[:, 0] > 0).sum()), "2023": int((total_act[:, 1] > 0).sum())},
        "topStation": {"name": top["name"], "total": top["total"]},
        "sample": SAMPLE,
    }
    insights = [
        {
            "key": "growth",
            "title": "骑行量",
            "value": f"{growth*100:+.0f}%",
            "text": f"2023 年 5 月较 2019 年同期，Citi Bike 骑行量变化 {growth*100:+.1f}%。",
            "tone": "cyan",
        },
        {
            "key": "feeder",
            "title": "地铁接驳",
            "value": f"{feeder23*100:.0f}%",
            "text": f"2023 年 5 月有 {feeder23*100:.1f}% 的骑行起终点位于地铁站 300 m 内。",
            "tone": "lime",
        },
        {
            "key": "member",
            "title": "会员占比",
            "value": f"{member_share23*100:.0f}%",
            "text": f"会员用户贡献了 {member_share23*100:.1f}% 的骑行；晚高峰 {peak_hour}:00 最繁忙。",
            "tone": "amber",
        },
    ]

    # --- write --------------------------------------------------------------
    log("writing JSON")
    write_json("meta.json", meta)
    write_json("insights.json", insights)
    write_json("stations.json", station_rows)
    write_json("hex8.json", hex8)
    write_json("hex9.json", hex9)
    sub_out = subway[["name", "lat", "lng", "lines"]].copy()
    sub_out["lat"] = sub_out["lat"].round(6)
    sub_out["lng"] = sub_out["lng"].round(6)
    write_json("subway.json", sub_out.to_dict("records"))
    boro_features = []
    for p in polygons:
        rings = []
        for ring in p["rings"]:
            s = simplify_ring(ring, 0.00025)
            if len(s) >= 4:
                rings.append(s)
        boro_features.append(
            {"type": "Feature", "properties": {"name": p["name"]},
             "geometry": {"type": "MultiPolygon", "coordinates": [[ring] for ring in rings]}}
        )
    write_json("boroughs.json", {"type": "FeatureCollection", "features": boro_features})
    write_json("flows.json", build_flow_export(flows, coord))
    write_json(
        "time.json",
        {
            "mayDaily": {"2019": daily_list(daily19, 2019, only_may=True), "2023": daily_list(daily23, 2023, only_may=True)},
            "full2019Daily": daily_list(daily19, 2019),
            "monthly2019": monthly_list,
            "heat": heat,
            "hourly": hourly,
            "borough": borough_rows,
        },
    )
    log(f"done in {time.time()-t_start:.1f}s")
    for f in sorted(os.listdir(OUT)):
        p = os.path.join(OUT, f)
        log(f"  {f}: {os.path.getsize(p)/1e6:.2f} MB")


def combine_duration(series_list):
    if not series_list:
        return pd.DataFrame(columns=["cnt", "dur"])
    s = pd.concat(series_list)
    return s.groupby(level=0).sum()


def combine_flow(series_list):
    if not series_list:
        return pd.DataFrame(columns=["o", "d", "cnt", "dur"])
    s = pd.concat(series_list)
    s = s.groupby(level=[0, 1, 2]).sum().reset_index()
    s.columns = ["o", "d", "user", "cnt", "dur"]
    s = s.groupby(["o", "d"], as_index=False).agg(cnt=("cnt", "sum"), dur=("dur", "sum"))
    return s


def combine2(series_list, keys):
    if not series_list:
        return pd.Series(dtype=float)
    s = pd.concat(series_list)
    return s.groupby(level=list(range(len(keys))), observed=True).sum()


def kmeans(X, k, iters=40, seed=7):
    rng = np.random.default_rng(seed)
    centers = X[rng.choice(len(X), k, replace=False)]
    labels = np.zeros(len(X), dtype=int)
    for _ in range(iters):
        d = ((X[:, None, :] - centers[None, :, :]) ** 2).sum(axis=2)
        new = d.argmin(axis=1)
        if np.array_equal(new, labels):
            break
        labels = new
        for j in range(k):
            if np.any(labels == j):
                centers[j] = X[labels == j].mean(axis=0)
    return labels, centers


def build_hex(station_rows, size):
    cells = {}
    for s in station_rows:
        q, r = hex_cell(s["lat"], s["lng"], size)
        key = f"{q},{r}"
        if key not in cells:
            cells[key] = {"q": q, "r": r, "v": [0] * 20}
        for i, n in enumerate(s["v"]):
            cells[key]["v"][i] += int(n)
    feats = []
    for key, c in cells.items():
        t = sum(c["v"])
        if t <= 0:
            continue
        feats.append(
            {
                "type": "Feature",
                "properties": {"c": key, "v": c["v"], "t": t},
                "geometry": {"type": "Polygon", "coordinates": [hex_polygon(c["q"], c["r"], size)]},
            }
        )
    feats.sort(key=lambda f: -f["properties"]["t"])
    return {"type": "FeatureCollection", "features": feats}


def build_flow_export(flows, coord):
    if not len(flows):
        return []
    flows = flows[flows["o"] != flows["d"]]
    # total across years, keep top 4000
    tot = flows.groupby(["o", "d"], as_index=False)["cnt"].sum().sort_values("cnt", ascending=False).head(4000)
    keep = set(zip(tot["o"], tot["d"]))
    out = []
    for (o, d), g in flows.groupby(["o", "d"]):
        if (o, d) not in keep:
            continue
        if o not in coord.index or d not in coord.index:
            continue
        row = {"o": o, "d": d, "n": {}, "m": {}}
        for r in g.itertuples():
            row["n"][str(int(r.year))] = int(r.cnt)
            row["m"][str(int(r.year))] = 0
        row["oLat"] = round(float(coord.loc[o, "lat"]), 6)
        row["oLng"] = round(float(coord.loc[o, "lng"]), 6)
        row["dLat"] = round(float(coord.loc[d, "lat"]), 6)
        row["dLng"] = round(float(coord.loc[d, "lng"]), 6)
        row["oName"] = str(coord.loc[o, "name"])
        row["dName"] = str(coord.loc[d, "name"])
        out.append(row)
    # add member ratio from member share not available here; fill later if needed
    return out


def write_json(name, obj):
    p = os.path.join(OUT, name)
    with open(p, "w", encoding="utf-8") as f:
        json.dump(obj, f, ensure_ascii=False, separators=(",", ":"))
    log(f"  wrote {name} ({os.path.getsize(p)/1e6:.2f} MB)")


if __name__ == "__main__":
    main()
