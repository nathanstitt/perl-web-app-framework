insert into templates_text (template) values ('
<center>
<table border=0 width=100%>
<tr><td width=33% align=left>
<TMPL_IF NAME="previous_chapter_id"><a href="<TMPL_VAR NAME="URL.BASE">/<TMPL_VAR NAME="book_id">/<TMPL_VAR NAME="URL.CHAP.DISPLAY"><TMPL_VAR NAME="previous_chapter_id">/index.html"><<- <TMPL_VAR NAME=previous_chapter_name></a>
<TMPL_ELSE>
<font color=grey><<-</font>
</TMPL_IF>
</td><td width=33% align=center>

<a href="<TMPL_VAR NAME="URL.BASE">/<TMPL_VAR NAME="book_id">/index.html"><TMPL_VAR NAME="book_name"></a><br>

<strong><TMPL_VAR NAME="chapter_name"></strong>
</td><td width=34% align=right>
<TMPL_IF NAME="next_chapter_id">
<a href="<TMPL_VAR NAME="URL.BASE">/<TMPL_VAR NAME="book_id">/<TMPL_VAR NAME="URL.CHAP.DISPLAY"><TMPL_VAR NAME="next_chapter_id">/index.html"><TMPL_VAR NAME=next_chapter_name> ->></a>
<TMPL_ELSE>
<font color=grey>->></font>
</TMPL_IF>
</td></tr>
</table>
</center>
');