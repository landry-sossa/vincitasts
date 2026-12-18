def test_search_does_not_execute_sql_injection_payload(client):
    client.post("/tasks", json={"title": "Tâche normale"})
    response = client.get("/tasks/search?q=' OR '1'='1")
    assert response.status_code == 200
    assert response.get_json() == []


def test_yaml_import_rejects_python_object_payload(client):
    payload = "!!python/object/apply:os.system ['echo unsafe']"
    response = client.post(
        "/tasks/import",
        data=payload,
        content_type="application/yaml",
    )
    assert response.status_code == 400


def test_wsgi_server_is_not_debug_or_public():
    source = open("wsgi.py", encoding="utf-8").read()
    assert "debug=True" not in source
    assert 'host="0.0.0.0"' not in source


def test_database_path_is_not_hardcoded_in_tmp():
    source = open("app/config.py", encoding="utf-8").read()
    assert "/tmp/vincitasks.db" not in source


def test_database_config_is_exposed_to_sqlite():
    from app.config import Config

    assert Config.DATABASE == Config.DB_PATH
