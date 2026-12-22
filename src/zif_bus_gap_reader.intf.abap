" Vendored from business-api (MIT). See LICENSES-THIRD-PARTY.txt.
INTERFACE zif_bus_gap_reader PUBLIC.
  TYPES: BEGIN OF ty_row,
           belnr TYPE string,
         END OF ty_row,
         ty_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
  "! Read one previously authorized business scope.
  METHODS read_numbers
    IMPORTING iv_scope TYPE string
    EXPORTING et_rows TYPE ty_rows
              ev_is_error TYPE abap_bool.
ENDINTERFACE.
