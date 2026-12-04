"""Tests for doc.lib.misc."""

from __future__ import annotations

from datetime import UTC, datetime
from zoneinfo import ZoneInfo

import pytest
from docma.lib.pdf import datetime_pdf_format, html_to_pdf


# ------------------------------------------------------------------------------
@pytest.mark.parametrize(
    'dt, expected',
    [
        (
            datetime(1998, 12, 23, 19, 52, 0, tzinfo=ZoneInfo('America/Los_Angeles')),
            "D:19981223195200-08'00'",
        )
    ],
)
def test_datetime_pdf_format_ok(dt: datetime, expected: str):
    assert datetime_pdf_format(dt) == expected


def test_datetime_pdf_format_now():
    assert datetime_pdf_format().startswith(datetime.now(UTC).strftime('D:%Y%m%d%H%M%S'))


def test_datetime_pdf_format_fail() -> None:
    with pytest.raises(ValueError, match='No timezone info'):
        datetime_pdf_format(datetime.now())


# ------------------------------------------------------------------------------
def test_html_to_pdf():
    """Do a half-hearted test of HTML to PDF (just make sure it runs)."""

    pdf = html_to_pdf('<HTML><BODY><H1>Hello World</H1></BODY></HTML>')
    assert len(pdf.pages) == 1
    assert pdf.pages[0].extract_text(0) == 'Hello World'
