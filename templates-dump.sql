--
-- Selected TOC Entries:
--
\connect - nathan
--
-- TOC Entry ID 2 (OID 106136)
--
-- Name: templates Type: TABLE Owner: nathan
--

CREATE TABLE "templates" (
	"name" character varying(30) NOT NULL,
	"template" text,
	CONSTRAINT "templates_pkey" PRIMARY KEY ("name")
);

--
-- Data for TOC Entry ID 3 (OID 106136) TABLE DATA templates
--

-- Disable triggers
UPDATE "pg_class" SET "reltriggers" = 0 WHERE "relname" ~* 'templates';
COPY "templates"  FROM stdin;
user.groups	<HTML>\
<HEAD>\
 <TITLE>User And Group Administration for <TMPL_VAR NAME=LastGroup></TITLE>\
</HEAD>\
<BODY bgcolor="#FFFFFF">\
<table border=0 width=100% cellpadding=5 cellspacing=0>\
  <tr bgcolor="#a4a0e8">\
    <td width=100%>\
       <TMPL_LOOP group_parents>\
         <TMPL_IF NAME="__LAST__">\
             <strong><TMPL_VAR NAME=group_name></strong>\
         <TMPL_ELSE>\
            <A HREF="/users/groups?gid=<TMPL_VAR NAME=gid>"><TMPL_VAR NAME=group_name> -></A>\
         </TMPL_IF>\
      </TMPL_LOOP>\
    </td>\
    <td align=right>\
      <font color=black><TMPL_VAR NAME=user_name></font>\
    </td>\
  </tr>\
</table>\
<table border=0 width=100% cellpadding=0 cellspacing=0>\
  <tr>\
    <td bgcolor="#997a7e" valign=top>\
       <form action=/user/groups method=post>\
          Add New Group:<hr>\
\	  <input type=text name=new_group size=15><br>\
          <input type=hidden name=gid value=<TMPL_VAR NAME=gid>>\
\	  <input type=submit name=create value=Create>\
      </form>\
    </td>\
    <td bgcolor="#34b5aa">\
       <form action=/user/user method=post>\
           Add New User:<hr>\
           <input type=hidden name=gid value=<TMPL_VAR NAME=gid>>\
\	   <input type=text name=login size=15><br>\
\	   <input type=submit name=create value=Create>\
       </form>\
    </td>\
  </tr>\
  <tr>\
    <td bgcolor="#bca9ac" valign=top>\
      Sub Groups:<hr>\
      <TMPL_IF NAME=group_children>\
      <UL>\
        <TMPL_LOOP NAME=group_children>\
           <LI><A HREF="/users/groups?gid=<TMPL_VAR NAME=gid>"><TMPL_VAR NAME=group_name></A></LI>\
        </TMPL_LOOP>\
      </UL>\
       <TMPL_ELSE>\
       No sub Groups.\
       </TMPL_IF>\
    </td>\
    <td bgcolor="#75efe5" valign=top colspan=2>\
      Users in group:<hr>\
      <TMPL_IF NAME=users_in_group>\
      <UL>\
      <TMPL_LOOP NAME=users_in_group>\
         <LI><A HREF="/user/user?uid=<TMPL_VAR NAME=uid>"><TMPL_VAR NAME=login></A></LI>\
      </TMPL_LOOP>\
      </UL>\
      <TMPL_ELSE>\
      No users in group\
      </TMPL_IF>\
    </td>\
  </tr>\
</table>\
</BODY>\
</HTML>\
\
\
\
\
\
\
\
\
\
\
\
\
\
\
\
\

user.login	<HTML>\
<HEAD>\
 <TITLE>Please Login</TITLE>\
</HEAD>\
<BODY BGCOLOR=white>\
<TMPL_IF NAME="Message"><font color=red><TMPL_VAR NAME=Message></font></TMPL_IF>\
Please Enter your login and password in the form below.\
<form action=login method=post>\
<p>\
Login:\
<input type=text name="login" size=15 maxsize=15>\
</p>\
<p>\
Password:\
<input type=password name="password" size=15 maxsize=15> \
</p>\
<p>\
<input type=submit name=submit value=submit>\
</form>\
</BODY>\
</HTML>
user.perms	<HTML>\
<HEAD>\
 <TITLE>Permission Administration for <TMPL_VAR NAME=object_name></TITLE>\
</HEAD>\
<BODY bgcolor="#FFFFFF">\
<table border=0 width=100% cellpadding=5 cellspacing=0>\
  <tr bgcolor="#a4a0e8">\
    <td width=100%>\
       <TMPL_LOOP parent_objects>\
         <TMPL_IF NAME="__LAST__">\
             <strong><TMPL_VAR NAME=object></strong>\
         <TMPL_ELSE>\
            <A HREF="/users/perms?poid=<TMPL_VAR ESCAPE=URL NAME=poid>"><TMPL_VAR NAME=object> -></A>\
         </TMPL_IF>\
      </TMPL_LOOP>\
    </td>\
    <td align=right>\
      <font color=black><TMPL_VAR NAME=user_name></font>\
    </td>\
  </tr>\
  <tr>\
     <td colspan=2 bgcolor="#34b5aa">\
     <form action=/user/perms method=post>\
     Add new object: \
     <input type=text name=new_object>\
     <input type=hidden name=poid value="<TMPL_VAR NAME=poid ESCAPE=URL>">\
     <input type=submit name=submit value=submit>\
     </form>\
     </td>\
  </tr>\
  <tr>\
    <td bgcolor="#bca9ac" valign=top colspan=2>\
      Sub Objects:<hr>\
      <TMPL_IF NAME=children_objects>\
      <UL>\
        <TMPL_LOOP NAME=children_objects>\
           <LI><A HREF="/users/perms?poid=<TMPL_VAR NAME=poid ESCAPE=URL>"><TMPL_VAR NAME=object></A></LI>\
        </TMPL_LOOP>\
      </UL>\
       <TMPL_ELSE>\
       No sub Objects.\
       </TMPL_IF>\
    </td>\
  </tr>\
</table>\
\
<!-- Begin Permissions Blocks -->\
\
<table border=0 width=100% cellpadding=5 cellspacing=0 bgcolor="#84aa7e">\
<tr><td><strong>Permissions for <TMPL_VAR NAME=object_name></strong></td></tr>\
</table>\
<table border=0 width=100% cellpadding=5 cellspacing=0 bgcolor="#84cc7e">\
<tr>\
   <td colspan=5 align=center>\
      <strong>Groups</strong><br>\
      <a href="<TMPL_VAR NAME=add_group_url>">Add new Group</a>\
   </td>\
</tr>\
<TMPL_IF NAME="group_perms">\
<tr>\
   <td>&nbsp;&nbsp;&nbsp;&nbsp;Group</td>\
   <td align=center>Grant Admin</td>\
   <td align=center>Admin</td>\
   <td align=center>Write</td>\
   <td align=center>Read</td>\
</tr>\
<TMPL_LOOP NAME="group_perms">\
<tr>\
   <td width="25%"><a  href="/user/perms?t=g&del=<TMPL_VAR NAME=pid>&poid=<TMPL_VAR NAME=poid>">X</a>&nbsp;<a href="/users/groups?gid=<TMPL_VAR NAME=gid>"><TMPL_VAR NAME=group></a></td>\
\
   <td  align=center bgcolor=red>\
     <a href="/user/perms?t=g&poid=<TMPL_VAR NAME=poid>&p=s&pid=<TMPL_VAR NAME=pid>&op=<TMPL_IF NAME="s">0">X<TMPL_ELSE>1">+</TMPL_IF></a>\
   </td>\
\
   <td  align=center bgcolor=red>\
     <a href="/user/perms?t=g&poid=<TMPL_VAR NAME=poid>&p=a&pid=<TMPL_VAR NAME=pid>&op=<TMPL_IF NAME="a">0">X<TMPL_ELSE>1">+</TMPL_IF></a>\
   </td>\
\
   <td  align=center bgcolor=red>\
     <a href="/user/perms?t=g&poid=<TMPL_VAR NAME=poid>&p=w&pid=<TMPL_VAR NAME=pid>&op=<TMPL_IF NAME="w">0">X<TMPL_ELSE>1">+</TMPL_IF></a>\
   </td>\
\
   <td  align=center bgcolor=red>\
     <a href="/user/perms?t=g&poid=<TMPL_VAR NAME=poid>&p=r&pid=<TMPL_VAR NAME=pid>&op=<TMPL_IF NAME="r">0">X<TMPL_ELSE>1">+</TMPL_IF></a>\
   </td>\
\
</tr>\
</TMPL_LOOP>\
<TMPL_ELSE>\
<tr>\
    <td colspan=5 align=center>\
       No permissions are set.\
    </td>\
</tr>\
</TMPL_IF>\
</table>\
\
<!-- End Groups, Begin Users -->\
\
<table border=0 width=100% cellpadding=5 cellspacing=0 bgcolor="#84ee7e">\
<tr>\
   <td colspan=5 align=center>\
      <strong>Users</strong><br>\
      <a href="<TMPL_VAR NAME=add_user_url>">Add new User</a>\
   </td>\
</tr>\
<TMPL_IF NAME="user_perms">\
<tr>\
   <td>&nbsp;&nbsp;&nbsp;&nbsp;User</td>\
   <td align=center>Grant Admin</td>\
   <td align=center>Admin</td>\
   <td align=center>Write</td>\
   <td align=center>Read</td>\
</tr>\
<TMPL_LOOP NAME="user_perms">\
<tr>\
   <td width="25%"><a  href="/users/perms?t=u&del=<TMPL_VAR NAME=pid>&poid=<TMPL_VAR NAME=poid>">X</a>&nbsp;<a href="/users/user?uid=<TMPL_VAR NAME=uid>"><TMPL_VAR NAME=login></a></td>\
\
   <td  align=center bgcolor=red>\
     <a href="/user/perms?t=u&poid=<TMPL_VAR NAME=poid>&p=s&pid=<TMPL_VAR NAME=pid>&op=<TMPL_IF NAME="s">0">X<TMPL_ELSE>1">+</TMPL_IF></a>\
   </td>\
\
   <td  align=center bgcolor=red>\
     <a href="/user/perms?t=u&poid=<TMPL_VAR NAME=poid>&p=a&pid=<TMPL_VAR NAME=pid>&op=<TMPL_IF NAME="a">0">X<TMPL_ELSE>1">+</TMPL_IF></a>\
   </td>\
\
   <td  align=center bgcolor=red>\
     <a href="/user/perms?t=u&poid=<TMPL_VAR NAME=poid>&p=w&pid=<TMPL_VAR NAME=pid>&op=<TMPL_IF NAME="w">0">X<TMPL_ELSE>1">+</TMPL_IF></a>\
   </td>\
\
   <td  align=center bgcolor=red>\
     <a href="/user/perms?t=u&poid=<TMPL_VAR NAME=poid>&p=r&pid=<TMPL_VAR NAME=pid>&op=<TMPL_IF NAME="r">0">X<TMPL_ELSE>1">+</TMPL_IF></a>\
   </td>\
\
</tr>\
</TMPL_LOOP>\
<TMPL_ELSE>\
<tr>\
    <td colspan=5 align=center>\
       No permissions are set.\
    </td>\
</tr>\
</TMPL_IF>\
</table>\
\
<!-- End User Permissions -->\
\
</BODY>\
</HTML>
user.user	<HTML>\
<HEAD>\
 <TITLE>User Administration for <TMPL_VAR NAME=login></TITLE>\
</HEAD>\
<BODY bgcolor="#0d1772">\
<table border=0 width=100% cellpadding=5 cellspacing=0>\
  <tr bgcolor="#a4a0e8">\
    <td>\
       User information for <TMPL_VAR NAME=login>, group:  <a href=/user/groups?gid=<TMPL_VAR NAME=gid>><TMPL_VAR NAME=group_name></a>\
    </td>\
    <td align=right>\
      <font color=black><TMPL_VAR NAME=login></font>\
    </td>\
  </tr>\
</table>\
<table border=0 width=100% cellpadding=5 cellspacing=0>\
<tr>\
   <td bgcolor="#bca9ac" valign=top>\
      <TMPL_IF NAME="password">\
         A new account for <TMPL_VAR NAME=login> has been created.<br>\
         The initial password for the account is:<br>\
         <TMPL_VAR NAME=password><br>\
          You should probably change this posthaste!\
      </TMPL_IF>\
      <TMPL_IF NAME="password_no_matchum">\
         <br>Sorry, but the passwords didn't match.  Try again typing \
         <strong>s l o w l y</strong> this time :)<br>\
      </TMPL_IF>\
     <TMPL_IF NAME="password_changed">\
        <br>The password has been changed.<br>\
     </TMPL_IF>\
     <br> \
     <form action=/user/user method=post>\
       New Password:<br>\
       <input type=password name=password1 size=15><br>\
       Confirm Password:<br>\
       <input type=password name=password2 size=15><br>\
       <input type=hidden name=uid value=<TMPL_VAR NAME=uid>>\
       <input type=submit name=update value=Update>\
     </form>\
   </td>\
  </tr>\
</table>\
</BODY>\
</HTML>\
\
\
\
\
\

user.user-finder	<HTML>\
<HEAD>\
 <TITLE>Select User</TITLE>\
</HEAD>\
<BODY bgcolor="#FFFFFF">\
<table border=0 width=100% cellpadding=5 cellspacing=0>\
  <tr bgcolor="#a4a0e8">\
    <td width=100%>\
       <TMPL_LOOP group_parents>\
         <TMPL_IF NAME="__LAST__">\
             <strong><TMPL_VAR NAME=group_name></strong>\
         <TMPL_ELSE>\
            <A HREF="/users/find-user?gid=<TMPL_VAR NAME=gid>&return_url=<TMPL_VAR NAME=return_url>&param_name=<TMPL_VAR NAME=param_name>"><TMPL_VAR NAME=group_name> -></A>\
         </TMPL_IF>\
      </TMPL_LOOP>\
    </td>\
    <td align=right>\
      <font color=black><TMPL_VAR NAME=user_name></font>\
    </td>\
  </tr>\
</table>\
<table border=0 width=100% cellpadding=0 cellspacing=0>\
  <tr>\
    <td bgcolor="#bc00ac" valign=top>\
      Users:<hr>\
      <TMPL_IF NAME=users_in_group>\
      <UL>\
      <TMPL_LOOP NAME=users_in_group>\
         <LI><A HREF="<TMPL_VAR NAME=url>"><TMPL_VAR NAME=login></A></LI>\
      </TMPL_LOOP>\
      </UL>\
      <TMPL_ELSE>\
      No users in group\
      </TMPL_IF>\
    </td>\
  </tr><tr>\
    <td bgcolor="#bca9ac" valign=top>\
      Sub Groups:<hr>\
      <TMPL_IF NAME=group_children>\
      <UL>\
        <TMPL_LOOP NAME=group_children>\
           <LI><A HREF="/users/find-user?gid=<TMPL_VAR NAME=gid>&return_url=<TMPL_VAR NAME=return_url>&param_name=<TMPL_VAR NAME=param_name>"><TMPL_VAR NAME=group_name></A></LI>\
        </TMPL_LOOP>\
      </UL>\
       <TMPL_ELSE>\
       No sub Groups.\
       </TMPL_IF>\
    </td>\
  </tr>\
</table>\
</body>\
</html>
user.group-finder	<HTML>\
<HEAD>\
 <TITLE>Select Group</TITLE>\
</HEAD>\
<BODY bgcolor="#FFFFFF">\
<table border=0 width=100% cellpadding=5 cellspacing=0>\
  <tr bgcolor="#a4a0e8">\
    <td width=100%>\
       <TMPL_LOOP group_parents>\
         <TMPL_IF NAME="__LAST__">\
             <strong><TMPL_VAR NAME=group_name></strong>\
         <TMPL_ELSE>\
            <A HREF="/users/group-finder?gid=<TMPL_VAR NAME=gid>&return_url=<TMPL_VAR NAME=return_url>&param_name=<TMPL_VAR NAME=param_name>"><TMPL_VAR NAME=group_name> -></A>\
         </TMPL_IF>\
      </TMPL_LOOP>\
    </td>\
    <td align=right>\
      <font color=black><TMPL_VAR NAME=user_name></font>\
    </td>\
  </tr>\
</table>\
<table border=0 width=100% cellpadding=0 cellspacing=0>\
  <tr>\
    <td bgcolor="#bca9ac" valign=top>\
      <center><a href="<TMPL_VAR NAME=select_group_url>">Select This Group</a></center>\
      Sub Groups:<hr>\
      <TMPL_IF NAME=group_children>\
      <UL>\
        <TMPL_LOOP NAME=group_children>\
           <LI><A HREF="/users/group-finder?gid=<TMPL_VAR NAME=gid>&return_url=<TMPL_VAR NAME=return_url>&param_name=<TMPL_VAR NAME=param_name>"><TMPL_VAR NAME=group_name></A></LI>\
        </TMPL_LOOP>\
      </UL>\
       <TMPL_ELSE>\
       No sub Groups.\
       </TMPL_IF>\
    </td>\
  </tr>\
</table>\
</body>\
</html>
500	<h1>500 Internal Server Error</h1>
template.modify	<HTML>\
<HEAD>\
 <TITLE>Template Management</TITLE>\
</HEAD>\
<BODY BGCOLOR=white><center>\
<form action="/templates/modify" method=post>\
<a href="/templates/index">Main</a><TMPL_VAR NAME="message">\
<input type=submit name=submit value=submit><br>\
<TEXTAREA WRAP="VIRTUAL" NAME="template_text" ROWS="27" COLS="80"><TMPL_VAR ESCAPE=HTML NAME="template_text"></TEXTAREA><input type=hidden name=template value=<TMPL_VAR NAME="template_name">>\
</form></center>\
</BODY>\
</HTML>\

user.test	<HTML>\
<HEAD>\
 <TITLE>Please Login</TITLE>\
</HEAD>\
<BODY BGCOLOR=white>\
\
Please Enter your login and password in the form below.\
<form action=login method=post>\
<p>\
Login:\
<input type=text name="login" size=15 maxsize=15>\
</p>\
<p>\
Password:\
<input type=password name="password" size=15 maxsize=15> \
</p>\
<p>\
<input type=submit name=submit value=submit>\
</form>\
</BODY>\
</HTML>
user.permstest	<HTML>\
<HEAD>\
 <TITLE>Please Login</TITLE>\
</HEAD>\
<BODY BGCOLOR=white>\
<hr><TMPL_VAR NAME=Message><hr>\
</BODY>\
</HTML>
user.logout	<HTML>\
<HEAD>\
 <TITLE>You have been Loged out</TITLE>\
</HEAD>\
<BODY BGCOLOR=white>\
You have been logged out of the site.  To log\
back in, please Enter your login and password in the form below.\
<form action=login method=post>\
<p>\
Login:\
<input type=text name="login" size=15 maxsize=15>\
</p>\
<p>\
Password:\
<input type=password name="password" size=15 maxsize=15> \
</p>\
<p>\
<input type=submit name=submit value=submit>\
</form>\
</BODY>\
</HTML>
template.index	<HTML>\
<HEAD>\
 <TITLE>Template Management</TITLE>\
</HEAD>\
<BODY BGCOLOR=white>\
<TMPL_LOOP NAME=Templates>\
<a href=/templates/modify?template=<TMPL_VAR NAME=name>><TMPL_VAR NAME=name></a><P>\
</TMPL_LOOP>\
</BODY>\
</HTML>
\.
-- Enable triggers
BEGIN TRANSACTION;
CREATE TEMP TABLE "tr" ("tmp_relname" name, "tmp_reltriggers" smallint);
INSERT INTO "tr" SELECT C."relname", count(T."oid") FROM "pg_class" C, "pg_trigger" T WHERE C."oid" = T."tgrelid" AND C."relname" ~* 'templates'  GROUP BY 1;
UPDATE "pg_class" SET "reltriggers" = TMP."tmp_reltriggers" FROM "tr" TMP WHERE "pg_class"."relname" = TMP."tmp_relname";
DROP TABLE "tr";
COMMIT TRANSACTION;

