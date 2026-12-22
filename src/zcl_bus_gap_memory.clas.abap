" Vendored from business-api (MIT). See LICENSES-THIRD-PARTY.txt.
CLASS zcl_bus_gap_memory DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_bus_gap_reader.
    DATA scope TYPE string.
    DATA rows TYPE zif_bus_gap_reader=>ty_rows.
ENDCLASS.

CLASS zcl_bus_gap_memory IMPLEMENTATION.
  METHOD zif_bus_gap_reader~read_numbers.
    CLEAR et_rows.
    ev_is_error = abap_true.
    CHECK iv_scope IS NOT INITIAL AND iv_scope = scope.
    et_rows = rows.
    CLEAR ev_is_error.
  ENDMETHOD.
ENDCLASS.
