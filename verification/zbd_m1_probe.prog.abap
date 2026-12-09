REPORT zbd_m1_probe.

" Diagnostic entry point only; install separately in an approved sandbox.
" Reuse canonical production objects, no copied business logic or real data.
PARAMETERS: p_all RADIOBUTTON GROUP md DEFAULT 'X',
            p_read RADIOBUTTON GROUP md,
            p_dev RADIOBUTTON GROUP md,
            p_miss RADIOBUTTON GROUP md.

START-OF-SELECTION.
  DATA lo_provider TYPE REF TO zif_bd_inventory.
  DATA lo_search TYPE REF TO zcl_bd_role_search.
  DATA lt_roles TYPE zif_bd_types=>ty_roles.
  DATA lv_expected TYPE i.
  DATA lv_title TYPE lvc_title.

  lo_provider = NEW zcl_bd_demo_provider( ).
  lo_search = NEW zcl_bd_role_search( lo_provider ).

  IF p_read = abap_true.
    lt_roles = lo_search->find( iv_role = 'DEMO_READER' ).
    lv_expected = 3.
  ELSEIF p_dev = abap_true.
    lt_roles = lo_search->find( iv_system = 'DEV' iv_client = '200' ).
    lv_expected = 1.
  ELSEIF p_miss = abap_true.
    lt_roles = lo_search->find( iv_role = 'DEMO_MISSING' ).
    lv_expected = 0.
  ELSE.
    lt_roles = lo_search->find( ).
    lv_expected = 5.
  ENDIF.

  IF lines( lt_roles ) <> lv_expected.
    MESSAGE 'M1 probe: unexpected synthetic row count' TYPE 'E'.
  ENDIF.

  lv_title = |M1 probe - synthetic rows: { lines( lt_roles ) }|.
  zcl_bd_alv=>show( EXPORTING iv_title = lv_title
                    CHANGING ct_table = lt_roles ).
