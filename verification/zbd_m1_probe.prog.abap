REPORT zbd_m1_probe.

" Diagnostic entry point only; install separately in an approved sandbox.
" Reuse canonical production objects, no copied business logic or real data.
PARAMETERS: p_all RADIOBUTTON GROUP md DEFAULT 'X',
            p_read RADIOBUTTON GROUP md,
            p_dev RADIOBUTTON GROUP md,
            p_miss RADIOBUTTON GROUP md,
            p_zero RADIOBUTTON GROUP md.

START-OF-SELECTION.
  DATA lo_provider TYPE REF TO zif_bd_inventory.
  DATA lo_search TYPE REF TO zcl_bd_role_search.
  DATA lt_roles TYPE zif_bd_types=>ty_roles.
  DATA lt_expected TYPE zif_bd_types=>ty_roles.
  DATA lv_title TYPE lvc_title.

  lo_provider = NEW zcl_bd_demo_provider( ).
  lo_search = NEW zcl_bd_role_search( lo_provider ).

  IF p_read = abap_true.
    lt_roles = lo_search->find( iv_role = 'DEMO_READER' ).
    lt_expected = VALUE #(
      ( system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'DEV' client_id = '200' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'QAS' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' ) ).
  ELSEIF p_dev = abap_true.
    lt_roles = lo_search->find( iv_system = 'DEV' iv_client = '200' ).
    lt_expected = VALUE #(
      ( system_id = 'DEV' client_id = '200' role_name = 'DEMO_READER' role_kind = 'SINGLE' ) ).
  ELSEIF p_miss = abap_true.
    lt_roles = lo_search->find( iv_role = 'DEMO_MISSING' ).
    CLEAR lt_expected.
  ELSEIF p_zero = abap_true.
    lt_roles = lo_search->find( iv_system = 'DEV' iv_client = '000' ).
    CLEAR lt_expected.
  ELSE.
    lt_roles = lo_search->find( ).
    lt_expected = VALUE #(
      ( system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'DEV' client_id = '100' role_name = 'DEMO_TEAM' role_kind = 'COMPOSITE' )
      ( system_id = 'DEV' client_id = '200' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'QAS' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'QAS' client_id = '100' role_name = 'DEMO_REVIEW' role_kind = 'COMPOSITE' ) ).
  ENDIF.

  IF lt_roles <> lt_expected.
    MESSAGE 'M1 probe: unexpected synthetic rows or order' TYPE 'E'.
  ENDIF.

  lv_title = |M1 probe - synthetic rows: { lines( lt_roles ) }|.
  zcl_bd_alv=>show( EXPORTING iv_title = lv_title
                    CHANGING ct_table = lt_roles ).
