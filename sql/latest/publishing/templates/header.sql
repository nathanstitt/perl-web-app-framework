insert into templates_text (template) values ('
<html>
<head>
    <title><TMPL_VAR NAME="book.title"></title>
    <meta http-equiv="KEYWORDS" content="<TMPL_VAR NAME="book.keywords">">
    <meta http-equiv="DESCRIPTION" content="<TMPL_VAR NAME="book.description">">
    <link rel="StyleSheet" href="<TMPL_VAR NAME="book.stylsheet.url">"  type="text/css">
</head>
<body bgcolor=white>
');