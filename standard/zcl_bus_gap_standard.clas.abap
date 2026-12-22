CLASS zcl_bus_gap_standard DEFINITION PUBLIC ABSTRACT CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_bus_gap_reader.
  PROTECTED SECTION.
    " Implement all required business checks for the current user and exact scope.
    METHODS authorized ABSTRACT IMPORTING scope TYPE string RETURNING VALUE(ok) TYPE abap_bool.
ENDCLASS.

CLASS zcl_bus_gap_standard IMPLEMENTATION.
  METHOD zif_bus_gap_reader~read_numbers.
    DATA row TYPE zif_bus_gap_reader=>ty_row.
    DATA batch TYPE zif_bus_gap_reader=>ty_rows.
    CLEAR et_rows.
    ev_is_error = abap_true.
    SPLIT iv_scope AT ';' INTO TABLE DATA(keys).
    CHECK lines( keys ) = 4.
    DATA(key1) = keys[ 1 ].
    CHECK key1 IS NOT INITIAL AND strlen( key1 ) <= 4.
    DATA(key2) = keys[ 2 ].
    CHECK key2 IS NOT INITIAL AND strlen( key2 ) <= 4.
    CHECK strlen( key2 ) = 4 AND key2 CO '0123456789'.
    DATA(key3) = keys[ 3 ].
    CHECK key3 IS NOT INITIAL AND strlen( key3 ) <= 10.
    CHECK strlen( key3 ) = 10 AND key3 CO '0123456789'.
    DATA(key4) = keys[ 4 ].
    CHECK key4 IS NOT INITIAL AND strlen( key4 ) <= 10.
    CHECK strlen( key4 ) = 10 AND key4 CO '0123456789'.
    CHECK key3 <= key4.
    CHECK authorized( iv_scope ) = abap_true.
    TRY.
        SELECT belnr FROM bkpf WHERE bukrs = @key1 AND gjahr = @key2 AND belnr BETWEEN @key3 AND @key4
          INTO TABLE @DATA(records) UP TO 501 ROWS.
        CHECK lines( records ) <= 500.
        LOOP AT records INTO DATA(record).
          CLEAR row.
          MOVE-CORRESPONDING record TO row.

          APPEND row TO batch.
        ENDLOOP.
        et_rows = batch.
        CLEAR ev_is_error.
      CATCH cx_root.
        CLEAR et_rows.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
