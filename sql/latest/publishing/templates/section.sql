insert into templates_text (template) values ('
<TMPL_INCLUDE "/publishing/default/header">
<TMPL_INCLUDE "/publishing/default/section-nav">
<hr>
<TMPL_LOOP NAME="paras">
<p><TMPL_VAR NAME="para"></p>
</TMPL_LOOP>
<hr>
<TMPL_INCLUDE "/publishing/default/section-nav">
<TMPL_INCLUDE "/publishing/default/footer">
');