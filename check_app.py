from app.app import app

with app.test_client() as client:
    response = client.get('/')
    assert response.status_code == 200
    assert 'Антон Доросев, БПМИН231С' in response.get_data(as_text=True)
    assert client.get('/missing').status_code == 404
print('HTTP 200, персональная страница и HTTP 404 проверены.')
