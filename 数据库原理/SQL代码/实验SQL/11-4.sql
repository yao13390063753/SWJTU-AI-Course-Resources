CREATE INDEX name_sort ON person(P_name);

CREATE INDEX birth_name ON person(BirthDate, P_name);

CREATE UNIQUE INDEX u_name_sort ON person(P_name);

CREATE CLUSTERED INDEX fact_idx ON salary(Fact DESC);

--(5)
DROP INDEX salary.fact_idx 

--DROP INDEX name_sort ON person
--DROP INDEX birth_name ON person