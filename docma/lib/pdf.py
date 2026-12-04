"""PDF related utilities."""

from __future__ import annotations

from datetime import UTC, datetime
from io import BytesIO

import weasyprint
from pypdf import PdfReader
from weasyprint.text.fonts import FontConfiguration
from weasyprint.urls import URLFetcher


# ------------------------------------------------------------------------------
def datetime_pdf_format(dt: datetime | None = None) -> str:
    """
    Convert a timezone aware datetime object into PDF format.

    See: https://www.verypdf.com/pdfinfoeditor/pdf-date-format.htm

    :param dt:  Timezone aware datetime object. Defaults to current time UTC

    """

    if not dt:
        dt = datetime.now(UTC)

    if dt.tzinfo is None:
        raise ValueError(f'No timezone info: {dt}')

    tz = dt.strftime('%z')
    tz_hh, tz_mm = tz[0:3], tz[3:5]

    return f"{dt.strftime('D:%Y%m%d%H%M%S')}{tz_hh}'{tz_mm}'"


# ------------------------------------------------------------------------------
def html_to_pdf(
    html_src: str,
    url_fetcher: URLFetcher | None = None,
    font_config: FontConfiguration | None = None,
) -> PdfReader:
    """
    Convert HTML source to PDF.

    Unfortunately, weasyprint's document construct is fairly opqaue and limited, with no
    real support for document composition or manipulation. So we basically use weasyprint
    to generate a PDF, write it out, then re-read it into a PyPDF PdfReader

    This is all done in memory. Should be ok in the context of this application but
    could add temp files if needed.

    :param html_src:    HTML source to convert (actual HTML -- not a file name).
    :param url_fetcher: Custom URL fetcher for WeasyPrint.
    :param font_config: WeasyPrint font configuration for @font-face rules.

    :return:            PyPDF PDF reader.
    """

    buf = BytesIO()
    parsed_html = weasyprint.HTML(string=html_src, url_fetcher=url_fetcher)
    parsed_html.write_pdf(buf, font_config=font_config)
    buf.seek(0)
    return PdfReader(buf)
