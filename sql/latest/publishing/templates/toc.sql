insert into templates_text (template) values ('
<h3>Table of Contents for:<br>
<TMPL_VAR NAME="name"></h3>
<ol>
<TMPL_LOOP NAME="toc">
<li>
<a href="<TMPL_VAR NAME="URL.BASE">/<TMPL_VAR NAME="book_id">/<TMPL_VAR NAME="URL.CHAP.DISPLAY"><TMPL_VAR NAME="id">/index.html">
<TMPL_VAR NAME="name"></a>
<TMPL_IF NAME="sections">
<ul>
<TMPL_LOOP NAME="sections">
<li>
<a href="<TMPL_VAR NAME="URL.SECT.DISPLAY">/<TMPL_VAR NAME="id">">
<TMPL_VAR NAME="name"></a>
</TMPL_LOOP>
</ul>
</TMPL_IF>
</TMPL_LOOP>
</ol>
');