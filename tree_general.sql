--- These are sample functions for the utilization of genealogical
--- indices in PostgreSQL
---    * The whole thing assumes that PL/pgsql is installed on the
---	 database; if that is not the case, install it first ...
---    * The counters are represented in base 159; they are determined
---	 by table lookups.
---    * There is an accompanying README file that explains the usage
---	 of this stuff

--- A BETTER solution would use user defined types; this implementation
--- avoids the usage of external programming languages.

--**********************************************************************
--- This part creates the encoding table for base b159; the data is
--- loaded at the end of the file
--**********************************************************************
CREATE TABLE _b159_tree_encodings (
        code_key int PRIMARY KEY,
	code char(1)
);

CREATE TABLE thread_lookups(
	code_key int PRIMARY KEY,
	code text
);


--- Encoding function for variable width encodings, no bounds to check.
CREATE FUNCTION _b159_tree_encode_v(int) RETURNS bpchar as
   ' DECLARE 
	num0 ALIAS FOR $1;
	result text;
	num int;
     BEGIN
	result := '''';
	num := num0;
	LOOP
	   SELECT (code || result) INTO result FROM _b159_tree_encodings WHERE code_key = (num % 159);
	   num := (num / 159);
	   EXIT WHEN num = 0;
        END LOOP;
	RETURN (result);
     END;'
   language 'plpgsql';

--- Encoding function for fixed width encodings, bounds checking.
CREATE FUNCTION _b159_tree_encode_f(int,int) RETURNS bpchar as
   ' DECLARE 
	num0 ALIAS FOR $1;
	width ALIAS FOR $2;
	result text;
	num int;
     BEGIN
	result := '''';
	num := num0;
	FOR count IN 1 .. width LOOP
	   SELECT (code || result) INTO result FROM _b159_tree_encodings WHERE code_key = (num % 159);
	   num := (num / 159);
        END LOOP;
	IF (NUM != 0) THEN
	   num := (159 ^ width - 1);
           RAISE EXCEPTION ''Number % too large for %-encoding: max is %'', num0, width, num;
	END IF;
	RETURN (result);
     END;'
   language 'plpgsql';
--**--------------------------------------------------------------------

--**********************************************************************
--* Some generic functions and operators for the manipulation of trees
--* using GIs. These are valid both for fixed and variable width
--* encodings. They are also independent of the base chosen.
--**********************************************************************

CREATE FUNCTION _b_tree_before(text,text) RETURNS boolean AS
   'DECLARE
	b BOOLEAN;
    BEGIN
	SELECT ($2 LIKE ($1 || ''%'') AND $2 != $1) INTO b;
	RETURN b;
    END;'
   language 'plpgsql';
CREATE FUNCTION _b_tree_after(text,text) RETURNS boolean AS
   'DECLARE
	b BOOLEAN;
    BEGIN
	SELECT ($1 LIKE ($2 || ''%'') AND $1 != $2) INTO b;
	RETURN b;
    END;'
   language 'plpgsql';
CREATE OPERATOR <<< (
   leftarg = text,
   rightarg = text,
   procedure = _b_tree_before,
   commutator = >>>
   );
CREATE OPERATOR >>> (
   leftarg = text,
   rightarg = text,
   procedure = _b_tree_after,
   commutator = <<<
   );

--- You also want functions and operators for determining if two nodes
--- are direct relatives; these, however, depend on the details of the
--- GI you might be using, and have to be defined accordingly. We
--- provide here functions only for encodings of fixed width set to
--- 2. This particular choice restricts the number of direct children
--- of any node to a maximum of 159^2 = 25281.

CREATE FUNCTION _b_tree_is_father(text,text) RETURNS boolean AS
   'DECLARE
	b BOOLEAN;
    BEGIN
	SELECT ($1 = substr($2,1,char_length($2)-2)) INTO b;
	RETURN b;
    END;'
   language 'plpgsql';
CREATE FUNCTION _b_tree_is_son(text,text) RETURNS boolean AS
   'DECLARE
	b BOOLEAN;
    BEGIN
	SELECT ($2 = substr($1,1,char_length($1)-2)) INTO b;
	RETURN b;
    END;'
   language 'plpgsql';
CREATE FUNCTION _b_tree_ancestor(text,int) RETURNS text AS
   'DECLARE
       son ALIAS FOR $1;
       degree ALIAS FOR $2;
       level int;
    BEGIN
       level := (char_length(son) / 2 - degree);
       IF level < 0 THEN
          RAISE EXCEPTION ''Node % has no ancestor of %th degree'',son,degree;
       END IF;
       RETURN substr(son,1, 2 * level);
    END;'
   language 'plpgsql';


CREATE FUNCTION _b_tree_father(text) RETURNS text AS
   'BEGIN
       RETURN _b_tree_ancestor($1,1);
    END;'
   language 'plpgsql';

CREATE FUNCTION _b_tree_level(text) RETURNS int AS
   'DECLARE 
	lev int;
    BEGIN
	SELECT  (char_length($1) / 2) INTO lev;
        RETURN lev;
    END;'
   language 'plpgsql';


--- operators for these functions
--* (a <!< b)  is equivalent to _b_tree_is_father(a,b)
CREATE OPERATOR <!< (
   leftarg = text,
   rightarg = text,
   procedure = _b_tree_is_father,
   commutator = >!>
   );
--* (a >!> b)  is equivalent to _b_tree_is_son(a,b)
CREATE OPERATOR >!> (
   leftarg = text,
   rightarg = text,
   procedure = _b_tree_is_son,
   commutator = <!<
   );
--* (@< a)  is equivalent to _b_tree_father(a)
CREATE OPERATOR @< (
   rightarg = text,
   procedure = _b_tree_father
   );
--* (## a)  is equivalent to _b_tree_level(a)
CREATE OPERATOR ## (
   rightarg = text,
   procedure = _b_tree_level
   );
--**--------------------------------------------------------------------


--------------------------------------------------
--- A function to return the next tid 
--- This has an unfortunent race condition!
--- it returns the next tid, but if it's used in
--- an insert the tid it returns may be snached
--- before it can be used.  You need to either 
--- use a user or table lock on inserts.
--------------------------------------------------
CREATE FUNCTION _next_tid(text) RETURNS text AS
   'DECLARE
	tid ALIAS for $1;
	ret text;
	return_val text;
   BEGIN
 	select 
		code
	from 
		_b159_tree_encodings
	where 
		code > (select substring(tid from (char_length(tid)) for 1)) 
	order by 
		code asc limit 1
	into ret;
	IF NOT FOUND THEN
		select
			code
		from
			_b159_tree_encodings
		where
			code > (select substring(tid from (char_length(tid)-1) for 1))
		order by
			code asc limit 1
		into ret;
		return_val := ret || ''0'';
	ELSE
		return_val := (select substring(tid from (char_length(tid)-1) for 1)) || ret;
	END IF;

	RETURN (return_val);
   END;'
   language 'plpgsql';


--**********************************************************************
--* Populate the table _b159_tree_encodings
--**********************************************************************

copy _b159_tree_encodings from stdin using delimiters '/' ;
0/0
1/1
2/2
3/3
4/4
5/5
6/6
7/7
8/8
9/9
10/:
11/;
12/A
13/B
14/C
15/D
16/E
17/F
18/G
19/H
20/I
21/J
22/K
23/L
24/M
25/N
26/O
27/P
28/Q
29/R
30/S
31/T
32/U
33/V
34/W
35/X
36/Y
37/Z
38/a
39/b
40/c
41/d
42/e
43/f
44/g
45/h
46/i
47/j
48/k
49/l
50/m
51/n
52/o
53/p
54/q
55/r
56/s
57/t
58/u
59/v
60/w
61/x
62/y
63/z
64/¡
65/¢
66/£
67/¤
68/¥
69/¦
70/§
71/¨
72/©
73/ª
74/«
75/¬
76/­
77/®
78/¯
79/°
80/±
81/²
82/³
83/´
84/µ
85/¶
86/·
87/¸
88/¹
89/º
90/»
91/¼
92/½
93/¾
94/¿
95/À
96/Á
97/Â
98/Ã
99/Ä
100/Å
101/Æ
102/Ç
103/È
104/É
105/Ê
106/Ë
107/Ì
108/Í
109/Î
110/Ï
111/Ð
112/Ñ
113/Ò
114/Ó
115/Ô
116/Õ
117/Ö
118/×
119/Ø
120/Ù
121/Ú
122/Û
123/Ü
124/Ý
125/Þ
126/ß
127/à
128/á
129/â
130/ã
131/ä
132/å
133/æ
134/ç
135/è
136/é
137/ê
138/ë
139/ì
140/í
141/î
142/ï
143/ð
144/ñ
145/ò
146/ó
147/ô
148/õ
149/ö
150/÷
151/ø
152/ù
153/ú
154/û
155/ü
156/ý
157/þ
158/ÿ
\.

--* A general no-op trigger funtion. Raises an exception communicating
--* the forbidden operation and table, plus any additional message
--* that might be passed by the trigger.
CREATE FUNCTION _b_tree_noop() RETURNS OPAQUE AS 
   'BEGIN
      RAISE EXCEPTION ''% is not allowed on table "%". %'', TG_OP, TG_RELNAME,TG_ARGV[0];
    RETURN NULL;
    END;'
   language 'plpgsql';
CREATE TRIGGER _b159_tree_encodings_noop
       BEFORE INSERT OR UPDATE OR DELETE ON _b159_tree_encodings 
       FOR EACH ROW
       EXECUTE PROCEDURE _b_tree_noop('');
