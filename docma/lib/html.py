"""HTML utilities."""

from __future__ import annotations

from copy import deepcopy

from bs4 import BeautifulSoup, Tag


# ------------------------------------------------------------------------------
def html_append(html1: BeautifulSoup, html2: BeautifulSoup) -> None:
    """Append head and body of a HTML document into another HTML document."""

    root1 = html1.html
    if root1 is None:
        root1 = html1.new_tag('html')
        html1.append(root1)

    # Merge head
    head1 = html1.head
    head2 = html2.head
    if head2:
        # Only create head1 if needed to hold head2 content
        if head1 is None:
            head1 = html1.new_tag('head')
            root1.insert(0, head1)
        for item in head2.contents:
            head1.append(deepcopy(item))

    body1 = html1.body
    body2 = html2.body
    if body1 is None:
        # Always ensure a body in the final document.
        body1 = html1.new_tag('body')
        root1.append(body1)

    if body2:
        for item in body2.contents:
            body1.append(deepcopy(item))
    elif root2 := html2.html:
        # Orphan content outside a body structure. Sloppy but possible.
        # Put it in the body so the output is at least valid HTML.
        for item in root2.children:
            if isinstance(item, Tag) and item.name == 'head':
                continue
            body1.append(deepcopy(item))
