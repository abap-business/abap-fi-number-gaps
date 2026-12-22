CLASS zcl_bus_gap DEFINITION PUBLIC FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    TYPES ty_amount TYPE p LENGTH 15 DECIMALS 3.
    TYPES: BEGIN OF ty_item,
             a TYPE string,
             b TYPE string,
             c TYPE string,
             d TYPE string,
           END OF ty_item,
           ty_items TYPE STANDARD TABLE OF ty_item WITH DEFAULT KEY,
           BEGIN OF ty_result,
             summary TYPE string,
             items TYPE ty_items,
             error TYPE string,
           END OF ty_result.
    CLASS-METHODS read
      IMPORTING reader TYPE REF TO zif_bus_gap_reader scope TYPE string
                param TYPE string option TYPE string OPTIONAL
      RETURNING VALUE(result) TYPE ty_result.
    CLASS-METHODS analyze
      IMPORTING input TYPE zif_bus_gap_reader=>ty_rows param TYPE string option TYPE string OPTIONAL
      RETURNING VALUE(result) TYPE ty_result.
ENDCLASS.

CLASS zcl_bus_gap IMPLEMENTATION.
  METHOD read.
    DATA rows TYPE zif_bus_gap_reader=>ty_rows.
    DATA failed TYPE abap_bool.
    IF reader IS NOT BOUND OR scope IS INITIAL.
      result-error = 'Supply a reader and an authorized scope.'.
      RETURN.
    ENDIF.
    reader->read_numbers( EXPORTING iv_scope = scope IMPORTING et_rows = rows ev_is_error = failed ).
    IF failed = abap_true.
      result-error = 'Could not load the requested scope.'.
      RETURN.
    ENDIF.
    result = analyze( input = rows param = param option = option ).
  ENDMETHOD.

  METHOD analyze.
    DATA rows TYPE zif_bus_gap_reader=>ty_rows.
    DATA row TYPE zif_bus_gap_reader=>ty_row.
    DATA out TYPE ty_item.
    IF param IS INITIAL.
      result-error = 'Enter First number.'.
      RETURN.
    ENDIF.
    rows = input.
    LOOP AT rows INTO row.
      IF row-belnr IS INITIAL.
        result-error = 'Check BELNR in the input rows.'.
        RETURN.
      ENDIF.
    ENDLOOP.

    TYPES ty_number TYPE p LENGTH 7 DECIMALS 0.
    DATA current TYPE ty_number.
    DATA upper TYPE ty_number.
    DATA missing TYPE ty_number.
    DATA number TYPE ty_number.
    DATA numbers TYPE SORTED TABLE OF ty_number WITH UNIQUE KEY table_line.
    IF param CN '0123456789' OR option CN '0123456789' OR option IS INITIAL
       OR strlen( param ) > 10 OR strlen( option ) > 10.
      result-error = 'Supply two numeric endpoints of at most ten digits.'.
      RETURN.
    ENDIF.
    current = param.
    upper = option.
    IF current > upper.
      result-error = 'The first number must not exceed the last.'.
      RETURN.
    ENDIF.
    LOOP AT rows INTO row.
      IF row-belnr CN '0123456789' OR strlen( row-belnr ) > 10.
        result-error = 'Document keys must be numeric and at most ten digits.'.
        RETURN.
      ENDIF.
      number = row-belnr.
      IF number >= current AND number <= upper.
        INSERT number INTO TABLE numbers.
      ENDIF.
    ENDLOOP.
    number = upper + 1.
    INSERT number INTO TABLE numbers.
    LOOP AT numbers INTO number.
      IF number > current.
        out-a = |{ current }|.
        out-b = |{ number - 1 }|.
        out-c = |{ number - current }|.
        out-d = 'Check source coverage'.
        missing = missing + number - current.
        APPEND out TO result-items.
      ENDIF.
      current = number + 1.
    ENDLOOP.
    result-summary = |Missing numbers: { missing } / Runs: { lines( result-items ) }|.
  ENDMETHOD.
ENDCLASS.
