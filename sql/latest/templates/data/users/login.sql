insert into templates_text (template) values ('<HTML>
<HEAD>
 <TITLE>Please Login</TITLE>
</HEAD>
<BODY BGCOLOR=white>
<TMPL_IF NAME="Message"><font color=red><TMPL_VAR NAME=Message></font></TMPL_IF>
Please Enter your login and password in the form below.
<form action=login method=post>
<p>
Login:
<input type=text name="login" size=15 maxsize=15>
</p>
<p>
Password:
<input type=password name="password" size=15 maxsize=15> 
</p>
<p>
<input type=submit name=submit value=submit>
</form>
</BODY>
</HTML>');

