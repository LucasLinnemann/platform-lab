from hello.config import Settings


def test_env_var_overrides_default(monkeypatch):
    monkeypatch.setenv("HELLO_ENVIRONMENT", "dev")
    assert Settings().environment == "dev"


def test_default_when_unset(monkeypatch):
    monkeypatch.delenv("HELLO_ENVIRONMENT", raising=False)
    assert Settings().environment == "local"
