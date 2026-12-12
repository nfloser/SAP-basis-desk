REPORT zbd_m1_probe.

" Diagnostic entry point only; install separately in an approved sandbox.
" Reuse canonical production objects, no copied business logic or real data.
PARAMETERS: p_all RADIOBUTTON GROUP md DEFAULT 'X',
            p_read RADIOBUTTON GROUP md,
            p_dev RADIOBUTTON GROUP md,
            p_miss RADIOBUTTON GROUP md,
            p_zero RADIOBUTTON GROUP md,
            p_suite RADIOBUTTON GROUP md.

TYPES ty_case TYPE c LENGTH 8.
CONSTANTS: c_all TYPE ty_case VALUE 'P_ALL',
           c_read TYPE ty_case VALUE 'P_READ',
           c_dev TYPE ty_case VALUE 'P_DEV',
           c_miss TYPE ty_case VALUE 'P_MISS',
           c_zero TYPE ty_case VALUE 'P_ZERO'.

START-OF-SELECTION.
  DATA(lo_search) = NEW zcl_bd_role_search( NEW zcl_bd_demo_provider( ) ).
  DATA lt_roles TYPE zif_bd_types=>ty_roles.
  DATA lv_ok TYPE abap_bool.

  IF p_suite = abap_true.
    DATA lt_cases TYPE STANDARD TABLE OF ty_case WITH EMPTY KEY.
    lt_cases = VALUE #( ( c_all ) ( c_read ) ( c_dev ) ( c_miss ) ( c_zero ) ).
    DATA lv_passed TYPE i.
    WRITE / 'M1 probe - synthetic search checks'.
    ULINE.
    LOOP AT lt_cases INTO DATA(lv_run).
      PERFORM run_case USING lo_search lv_run CHANGING lt_roles lv_ok.
      IF lv_ok = abap_true.
        lv_passed = lv_passed + 1.
        WRITE / |{ lv_run } PASS { lines( lt_roles ) } row(s)|.
      ELSE.
        WRITE / |{ lv_run } FAIL { lines( lt_roles ) } row(s)|.
      ENDIF.
    ENDLOOP.
    ULINE.
    WRITE / |{ lv_passed } of { lines( lt_cases ) } checks passed|.
    RETURN.
  ENDIF.

  DATA(lv_case) = c_all.
  IF p_read = abap_true.
    lv_case = c_read.
  ELSEIF p_dev = abap_true.
    lv_case = c_dev.
  ELSEIF p_miss = abap_true.
    lv_case = c_miss.
  ELSEIF p_zero = abap_true.
    lv_case = c_zero.
  ENDIF.

  PERFORM run_case USING lo_search lv_case CHANGING lt_roles lv_ok.
  IF lv_ok = abap_false.
    MESSAGE 'M1 probe: unexpected synthetic rows or order' TYPE 'E'.
  ENDIF.

  DATA(lv_title) = CONV lvc_title( |M1 probe - synthetic rows: { lines( lt_roles ) }| ).
  zcl_bd_alv=>show( EXPORTING iv_title = lv_title
                    CHANGING ct_table = lt_roles ).

FORM run_case USING io_search TYPE REF TO zcl_bd_role_search
                    iv_case TYPE ty_case
              CHANGING ct_roles TYPE zif_bd_types=>ty_roles
                       cv_ok TYPE abap_bool.
  DATA lt_expected TYPE zif_bd_types=>ty_roles.

  IF iv_case = c_read.
    ct_roles = io_search->find( iv_role = 'DEMO_READER' ).
    lt_expected = VALUE #(
      ( system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'DEV' client_id = '200' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'QAS' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' ) ).
  ELSEIF iv_case = c_dev.
    ct_roles = io_search->find( iv_system = 'DEV' iv_client = '200' ).
    lt_expected = VALUE #(
      ( system_id = 'DEV' client_id = '200' role_name = 'DEMO_READER' role_kind = 'SINGLE' ) ).
  ELSEIF iv_case = c_miss.
    ct_roles = io_search->find( iv_role = 'DEMO_MISSING' ).
    CLEAR lt_expected.
  ELSEIF iv_case = c_zero.
    ct_roles = io_search->find( iv_system = 'DEV' iv_client = '000' ).
    CLEAR lt_expected.
  ELSE.
    ct_roles = io_search->find( ).
    lt_expected = VALUE #(
      ( system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'DEV' client_id = '100' role_name = 'DEMO_TEAM' role_kind = 'COMPOSITE' )
      ( system_id = 'DEV' client_id = '200' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'QAS' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'QAS' client_id = '100' role_name = 'DEMO_REVIEW' role_kind = 'COMPOSITE' ) ).
  ENDIF.

  cv_ok = xsdbool( ct_roles = lt_expected ).
ENDFORM.
