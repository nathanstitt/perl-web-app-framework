insert into templates_text (template) values ('
<TMPL_INCLUDE "/publishing/default/header">
<center>
<h3><TMPL_VAR NAME="name"><br>
By<br>
<TMPL_VAR NAME="author_first_name"> <TMPL_VAR NAME="author_last_name">
</h3>
</center>
<p>
<hr>
<TMPL_INCLUDE NAME="/publishing/default/toc">
<hr>
Copyright <TMPL_VAR NAME="copyright_year">, <TMPL_VAR NAME="copyright_holder"></p>
<p>
<TMPL_INCLUDE "/publishing/default/footer">
');