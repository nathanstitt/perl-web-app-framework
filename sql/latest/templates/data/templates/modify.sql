insert into templates_text (template) values ('<HTML>
<HEAD>
<TITLE>Template Management</TITLE>
</HEAD>
<BODY BGCOLOR=white>
<TMPL_INCLUDE NAME="/upper-tree-branch-widget">
<center>
<form action="/templates/modify<TMPL_VAR NAME=name>" method=post>
<TMPL_VAR NAME="message">
<input type=submit name=submit value=submit><br>
<TEXTAREA WRAP="VIRTUAL" NAME="template_text" ROWS="27" COLS="80"><TMPL_VAR ESCAPE=HTML NAME="template_text"></TEXTAREA><input type=hidden name=text_id value=<TMPL_VAR NAME="text_id">>
</form></center>
</BODY>
</HTML>');