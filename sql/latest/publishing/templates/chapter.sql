insert into templates_text (template) values ('
<TMPL_INCLUDE "/templates/publishing/default/header">
<TMPL_INCLUDE NAME="/publishing/default/chapter-nav">
<hr>
<TMPL_LOOP NAME="paras">
<p><TMPL_VAR NAME="para"></p>

</TMPL_LOOP>
<p>
<TMPL_INCLUDE "/templates/publishing/default/footer">
');