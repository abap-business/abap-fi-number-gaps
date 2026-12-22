CLASS ltcl_test DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA reader TYPE REF TO zcl_bus_gap_memory.
    METHODS setup.
    METHODS evidence FOR TESTING.
    METHODS example FOR TESTING.
    METHODS changed_input FOR TESTING.
    METHODS wrong_scope FOR TESTING.
    METHODS invalid_input FOR TESTING.
ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.
  METHOD setup.
    DATA row TYPE zif_bus_gap_reader=>ty_row.
    CREATE OBJECT reader.
    reader->scope = 'EXAMPLE'.
    CLEAR row.
    row-belnr = '1000'.
    APPEND row TO reader->rows.
    CLEAR row.
    row-belnr = '1001'.
    APPEND row TO reader->rows.
    CLEAR row.
    row-belnr = '1004'.
    APPEND row TO reader->rows.
    CLEAR row.
    row-belnr = '1005'.
    APPEND row TO reader->rows.
    CLEAR row.
    row-belnr = '1009'.
    APPEND row TO reader->rows.
    CLEAR row.
    row-belnr = '1010'.
    APPEND row TO reader->rows.
  ENDMETHOD.
  METHOD evidence.
    DATA r TYPE zcl_bus_gap=>ty_result.
    DATA item TYPE zcl_bus_gap=>ty_item.
    DATA row TYPE zif_bus_gap_reader=>ty_row.
    row-belnr = '0000001004'.
    APPEND row TO reader->rows.
    r = zcl_bus_gap=>analyze( input = reader->rows param = '1000' option = '1010' ).
    cl_abap_unit_assert=>assert_initial( r-error ).
    READ TABLE r-items INDEX 1 INTO item.
    cl_abap_unit_assert=>assert_equals( act = item-a exp = '1002' ).
    cl_abap_unit_assert=>assert_equals( act = item-b exp = '1003' ).
    cl_abap_unit_assert=>assert_equals( act = lines( r-items ) exp = 2 ).
  ENDMETHOD.
  METHOD example.
    DATA r TYPE zcl_bus_gap=>ty_result.
    r = zcl_bus_gap=>read( reader = reader scope = 'EXAMPLE' param = '1000' option = '1010' ).
    cl_abap_unit_assert=>assert_initial( r-error ).
    cl_abap_unit_assert=>assert_char_cp( act = r-summary exp = 'Missing numbers: 5*' ).
    cl_abap_unit_assert=>assert_not_initial( r-items ).
  ENDMETHOD.
  METHOD changed_input.
    DATA r TYPE zcl_bus_gap=>ty_result.
    r = zcl_bus_gap=>analyze( input = reader->rows param = '1004' option = '1010' ).
    cl_abap_unit_assert=>assert_initial( r-error ).
    cl_abap_unit_assert=>assert_char_cp( act = r-summary exp = 'Missing numbers: 3*' ).
  ENDMETHOD.
  METHOD wrong_scope.
    DATA r TYPE zcl_bus_gap=>ty_result.
    r = zcl_bus_gap=>read( reader = reader scope = 'OTHER' param = '1000' option = '1010' ).
    cl_abap_unit_assert=>assert_not_initial( r-error ).
    cl_abap_unit_assert=>assert_initial( r-items ).
  ENDMETHOD.
  METHOD invalid_input.
    DATA r TYPE zcl_bus_gap=>ty_result.
    r = zcl_bus_gap=>analyze( input = reader->rows param = `` option = '1010' ).
    cl_abap_unit_assert=>assert_not_initial( r-error ).
    cl_abap_unit_assert=>assert_initial( r-items ).
  ENDMETHOD.
ENDCLASS.
