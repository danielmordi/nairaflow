def test_nairaflow_package_imports():
    import nairaflow

    assert nairaflow is not None


def test_project_name():
    expected_name = "nairaflow"

    assert expected_name == "nairaflow"
