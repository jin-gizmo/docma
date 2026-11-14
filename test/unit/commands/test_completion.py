"""Test `docma completion` command."""

from __future__ import annotations

import sys

from docma.cli import docma


# ------------------------------------------------------------------------------
def test_cmd_completion_ok(monkeypatch, capsys):
    monkeypatch.setattr(sys, 'argv', ['*', 'completion', '--shell', 'bash'])
    docma.main()
    stdout = capsys.readouterr().out
    assert stdout.startswith('#compdef ')
