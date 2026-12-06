import { createRoot } from "react-dom/client";
import App from "./App";

// No CSS imports here: the standalone HTML inlines both styles.css and
// maplibre-gl.css.  This entry is bundled to an IIFE so it also works from
// file:// without ES-module CORS restrictions.
createRoot(document.getElementById("root")!).render(<App />);
