# abap-fi-number-gaps

Find missing runs of numeric accounting document numbers in a bounded interval.

**[Try the browser demo](https://abap-business.github.io/app-fi-number-gaps/)** · [abap2UI5 app](https://github.com/abap-business/app-fi-number-gaps)

## Scope

Use one company code, fiscal year and number range. Include interval endpoints. Only numeric keys up to ten digits are supported. A missing number in the supplied set is not proof of a posting error. Check archives, buffering and other logs before drawing conclusions.

## Use in ABAP

Install with abapGit. The portable core reads typed rows from `zif_bus_gap_reader`.
See [ABAP Unit examples](src/zcl_bus_gap.clas.testclasses.abap) for an executable fixture.

```abap
DATA(result) = zcl_bus_gap=>analyze(
  input = rows param = `1000` option = `1010` ).
```

`param` is First number. `option` is Last number.
Check `result-error` first. The four output columns are First missing / Last missing / Count / Finding.

## Data access

`zcl_bus_gap=>read` accepts a reader and an explicit scope. The vendored
`read_numbers` contract includes a memory implementation for tests.
The [optional Standard ABAP reader](standard/zcl_bus_gap_standard.clas.abap) is outside the abapGit source tree.
Import its class and XML separately for Standard ABAP 7.50+, subclass it and implement
`authorized` for the current user and the entire requested scope before use.
The key format is `company;year;low;high` with internal SAP keys. It rejects extracts over 500 rows.
Check the mapping, release-specific fields, access policy and results on your SAP system.
The reader is syntax checked without a live SAP dictionary. For Cloud supply your own released data provider.

## Reproducible build

Run `npm ci` and `npm test` with Node.js 22. CI checks the portable code under
Standard, Cloud and 7.02 syntax settings, lints the Standard reader separately
and executes transpiled ABAP Unit tests. The build needs no private repository.

[Vendor manifest](.github/business-api.json) · [MIT notice](LICENSES-THIRD-PARTY.txt).
Maintainers can run `python3 scripts/vendor.py /path/to/business-api --check`
against the pinned checkout. Review an updated pin, regenerate without `--check`
and inspect the diff before testing.
