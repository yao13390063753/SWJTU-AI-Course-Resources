
ALTER TABLE person
ADD CONSTRAINT unique_pno_pname
UNIQUE (P_no, P_name);
