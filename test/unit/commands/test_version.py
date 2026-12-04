"""Test `docma version` command."""

import sys

from docma import __version__, __version_info__
from docma.cli import docma


# ------------------------------------------------------------------------------
def test_cmd_version_ok(capsys, monkeypatch) -> None:
    """Test the "version" command."""

    monkeypatch.setattr(sys, 'argv', ['docma', 'version'])

    assert docma.main() == 0
    assert capsys.readouterr().out.strip() == __version__


# ------------------------------------------------------------------------------
def test_cmd_version_all_ok(capsys, monkeypatch) -> None:
    """Test the "version" command."""

    monkeypatch.setattr(sys, 'argv', ['docma', 'version', '--all'])

    assert docma.main() == 0
    out = capsys.readouterr().out.splitlines()
    assert __version__ in out[0]
    assert str(__version_info__['template']['write']) in out[1]
    assert str(__version_info__['template']['read'][0]) in out[2]
