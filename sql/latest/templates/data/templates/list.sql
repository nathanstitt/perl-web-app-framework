insert into templates_text (template) values ('<HTML>
<HEAD>
<TITLE>Template Management</TITLE>
</HEAD>
<BODY BGCOLOR=white>
<TMPL_INCLUDE NAME="/upper-tree-branch-widget">
<table border=0>
<TMPL_LOOP NAME=Templates><tr>
<td><strong><TMPL_VAR NAME=name></strong></td>
<td><TMPL_VAR NAME=created></td>
<td><a href="<TMPL_VAR NAME="URL.TEMPLATES.LIST"><TMPL_VAR NAME=path>">GO</a></td>
<td><a href="<TMPL_VAR NAME="URL.TEMPLATES.MODIFY"><TMPL_VAR NAME=path>">EDIT</a></td>
<td><a href="<TMPL_VAR NAME="URL.TEMPLATES.LIST"><TMPL_VAR NAME=path>?del=1">DELETE</a></td>
</tr>
</TMPL_LOOP>
</table>
New Template: 
<form method=post action="<TMPL_VAR NAME="URL.TEMPLATES.LIST"><TMPL_VAR NAME=path>">
<input type=text name=new>
</form>
</BODY>
</HTML>');