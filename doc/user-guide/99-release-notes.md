
# Release Notes

## Version 3

#### Version 3.0.0

*   A breaking change was made to the URL fetcher system in
    [WeasyPrint v70](https://github.com/Kozea/WeasyPrint/releases/tag/v70.0).
    Thanks to Alex Boul for making the changes in **docma** to accommodate this.

*   A new `completion` subcommand has been added to the **docma** CLI to
    generate command completion scripts for common shells (**zsh**, **bash**
    etc.).  See [Command Line Completion](#command-line-completion).

*   A new `version` subcommand has been added to the **docma** CLI. This
    supersedes the `-v`/`--version` option which is now deprecated and will be
    removed in the next (minor) release. Use `docma version` instead.
    Additional information about **docma** template format versions is printed
    using `docma version --all`. This also clarifies the distinction between the
    **docma** (code) version and the **docma** template format version. Docma
    v2.* and v3.0.0 use the same v2 template format.

*   Start-up performance for the **docma** CLI has improved significantly thanks
    to switching to lazy imports on the big packages.

*   Some incremental enhancements to the build process have been done. Type
    `make` to see help. Examples include:

    *   Better makefile help
        (See [Makehelp](https://github.com/jin-gizmo/makehelp)).
    *   Addition of security scanning with [Trivy](https://trivy.dev).
    *   Prerequisites checking (See [req](https://github.com/jin-gizmo/req)).
    *   Improved support for upgrading the dev virtualenv with `make upgrade`.

*   A change has been made to the process of appending HTML documents to a base
    HTML document.  Previously, any non-HEAD content outside the scope of a BODY
    element, was placed outside of the enclosing `<HTML>` / `</HTML>` envelope
    in the resulting document. Now, this rogue content is appended to the BODY
    of the resulting document. The situation should not arise at all in
    well-formed HTML but at least now the result has a better chance of being
    valid HTML.

*   A number of changes have been made to the **docma** docker image:

    *   Python 3.14 is used (previously 3.12).
    *   The base image has switched from Amazon Linux 2023 (full) to its minimal 
        incarnation. This has no impact on **docma** itself.
    *   Dockerfiles are included for a Python 3.14 (slim) image base for those
        that prefer a Debian foundation, as well as for the full Amazon Linux
        2023 base. `make help` explains how to access these.

*   A number of largely cosmetic changes have been made to improve type hints
    and static type analysis. [^Rant]


[^Rant]:
    `<RANT>`

    On the whole, type hinting in Python is probably a good thing but
    we're now in danger of having too much of a good thing as Python enters its
    Rococo period.

    What was once a minimal language extension that provided genuine benefits is
    rapidly becoming an overbearing language in its own right.

    Don't get me started on generics and the match / case footgun.

    Enough already.

    For a horrible example of what can happen, have a look at C. Something that
    was lean and beautiful in K&R is now an encrusted mess after committees got
    their gums into it.

    `</RANT>`


## Version 2

#### Version 2.2.0

*   The Jinja subsystem has been refactored substantially (backward compatible).
    Changes include:

    *   Region specific filters are now named with the 2 character ISO country
        code as a prefix. e.g. [au.ABN](#jinja-filter-auabn) replaces `abn` and
        [au.ACN](#jinja-filter-auacn) replaces `acn`.  Using the old forms will
        still work but produces a deprecation warning.

    *   Adding new generic and region specific filters has been simplified.

    *   **Docma** templates now support [locales](#locale-in-docma-templates). A
        locale is a string such as `en_AU`, `fr_CA`, etc and can
        influence the behaviour of things such as
        [Jinja filters](#docma-jinja-filters).

    *   The names of **docma** custom Jinja filters, Jinja tests and
        [format checkers](#docma-format-checkers) are case insensitive.

*   The following Jinja filters have been added for use in document templates.
    These are all locale / region aware. Credit to the
    [Babel](https://babel.pocoo.org) and
    [phonenumbers](https://pypi.org/project/phonenumbers/) packages for making
    this possible. All of the filters come with sensible defaults. The Babel based
    filters in particular provide a high degree of control over formatting using
    the [Locale Data Markup Language
    specification](https://unicode.org/reports/tr35/tr35-numbers.html#Number_Format_Patterns)
    (LDML) if the defaults don't suit.

    *   [phone](#jinja-filter-phone)  formats international phone numbers.
        
    *   [currency](#jinja-filter-currency) formats international currencies.
        This also provides support for currency specific filters such as `AUD` ,
        `EUR`, `GBP` for a wide range of currencies. The older `dollars` filter
        is still supported but discouraged (not deprecated, as such).

    *   [decimal](#jinja-filter-decimal) and
        [compact_decimal](#jinja-filter-compact_decimal) format numbers using
        locale specific conventions.

    *   [percent](#jinja-filter-decimal) formats percentages using locale
        specific conventions.

    *   [date](#jinja-filter-date), [datetime](#jinja-filter-datetime),
        [time](#jinja-filter-time) and [timedelta](#jinja-filter-timedelta)
        format datetime elements using locale specific conventions.

    *   [parse_date](#jinja-filter-parse_date) and
        [parse_time](#jinja-filter-parse_time) parse dates and times into the
        appropriate Python objects using locale specific conventions.

*   A new suite of [format checkers](#docma-format-checkers) has
    been introduced. These serve the dual purpose of being available as `format`
    entries for string objects in JSON Schema specifications as well as custom
    Jinja tests.

*   The following changes have been made to the `docma new` command used to
    create a new document template:

    *   Some basic validation has been added to user input values.

    *   The default `locale` for the template must now be specified.

*   The [docma.format](#rendering-parameters-provided-by-docma) rendering
    parameter has been added to indicate the type of output document being
    produced, `HTML` or `PDF`.

*   Some minor improvements in error messages for database related errors have
    been made. (Credit MN.)

*   Added the `make count` target to count lines of code, doc, stuff. Why not?

*   Converted user guide to mkdocs material.

#### Version 2.1.0

This is the open source base release.

Changes from v2.0.0 are:

*   Updated CLI install approach.

*   Incremental increase in test coverage.

*   Editorial changes in the user guide.

*   Docker build switched to buildkit.

*   The size limit on imported documents has been increased from 5MB to 10MB.
