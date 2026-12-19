from flask import Flask

app = Flask(__name__)


@app.get("/")
def index():
    return """<!doctype html>
<html lang="ru">
<head>
    <meta charset="utf-8">
    <title>Практическая работа №13</title>
</head>
<body>
    <h1>Приложение Flask работает</h1>
    <p>Антон Доросев, БПМИН231С</p>
    <p>Образ подготовлен Packer и Ansible.</p>
</body>
</html>"""
