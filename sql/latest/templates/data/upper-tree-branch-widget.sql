insert into templates_text (template) values ('
<TMPL_IF NAME="upper-tree-branch">
	<TMPL_LOOP NAME="upper-tree-branch">
		<TMPL_UNLESS NAME="__FIRST__">
			&nbsp;&nbsp;::
		</TMPL_UNLESS>
		<TMPL_IF NAME="__LAST__">
			<strong><TMPL_VAR NAME=name></strong>
		<TMPL_ELSE>
			<a href="<TMPL_VAR NAME="link">"><TMPL_VAR NAME=name></a>
		</TMPL_IF>
	</TMPL_LOOP>
</TMPL_IF>
<hr>');