"""The settings `lds-reference refresh` connects with, read from the same variables as dbt."""

from lds_reference_tools.metadata import connection_params

BASE = {"SNOWFLAKE_ACCOUNT": "acct", "SNOWFLAKE_USER": "me"}


def test_signs_in_through_the_browser_by_default():
    params = connection_params({**BASE, "SNOWFLAKE_ROLE": "r", "SNOWFLAKE_WAREHOUSE": ""})
    assert params["authenticator"] == "externalbrowser"
    assert params["role"] == "r"
    assert "warehouse" not in params  # empty means unset
    assert "private_key_file" not in params


def test_key_pair_replaces_the_authenticator():
    params = connection_params({**BASE, "SNOWFLAKE_PRIVATE_KEY_PATH": "/k.p8"})
    assert params["private_key_file"] == "/k.p8"
    assert "authenticator" not in params
    assert "private_key_password" not in params


def test_an_encrypted_key_uses_its_passphrase():
    params = connection_params(
        {
            **BASE,
            "SNOWFLAKE_PRIVATE_KEY_PATH": "/k.p8",
            "SNOWFLAKE_PRIVATE_KEY_PASSPHRASE": "secret",
        }
    )
    assert params["private_key_password"] == "secret"
