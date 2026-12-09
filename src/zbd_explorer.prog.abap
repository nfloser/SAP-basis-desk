REPORT zbd_explorer.

TYPES: BEGIN OF ty_role,
         system_id TYPE c LENGTH 3,
         client_id TYPE n LENGTH 3,
         role_name TYPE c LENGTH 30,
         role_kind TYPE c LENGTH 12,
       END OF ty_role,
       ty_roles TYPE STANDARD TABLE OF ty_role WITH EMPTY KEY.

INTERFACE lif_inventory.
  METHODS list_roles RETURNING VALUE(rt_roles) TYPE ty_roles.
ENDINTERFACE.

CLASS lcl_demo DEFINITION FINAL.
  PUBLIC SECTION.
    INTERFACES lif_inventory.
ENDCLASS.

CLASS lcl_search DEFINITION FINAL.
  PUBLIC SECTION.
    METHODS constructor IMPORTING io_provider TYPE REF TO lif_inventory.
    METHODS find IMPORTING iv_system TYPE ty_role-system_id OPTIONAL
                           iv_client TYPE ty_role-client_id OPTIONAL
                           iv_role TYPE ty_role-role_name OPTIONAL
                 RETURNING VALUE(rt_roles) TYPE ty_roles.
  PRIVATE SECTION.
    DATA mo_provider TYPE REF TO lif_inventory.
ENDCLASS.

CLASS lcl_demo IMPLEMENTATION.
  METHOD lif_inventory~list_roles.
    rt_roles = VALUE #(
      ( system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'DEV' client_id = '200' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'DEV' client_id = '100' role_name = 'DEMO_TEAM' role_kind = 'COMPOSITE' )
      ( system_id = 'QAS' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' ) ).
  ENDMETHOD.
ENDCLASS.

CLASS lcl_search IMPLEMENTATION.
  METHOD constructor.
    ASSERT io_provider IS BOUND.
    mo_provider = io_provider.
  ENDMETHOD.
  METHOD find.
    DATA(lt_roles) = mo_provider->list_roles( ).
    LOOP AT lt_roles INTO DATA(ls_role).
      IF iv_system IS NOT INITIAL AND ls_role-system_id <> iv_system.
        CONTINUE.
      ENDIF.
      IF iv_client IS SUPPLIED AND ls_role-client_id <> iv_client.
        CONTINUE.
      ENDIF.
      IF iv_role IS NOT INITIAL AND ls_role-role_name <> iv_role.
        CONTINUE.
      ENDIF.
      APPEND ls_role TO rt_roles.
    ENDLOOP.
    SORT rt_roles BY system_id client_id role_name.
  ENDMETHOD.
ENDCLASS.

CLASS lcl_compare DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_row,
             role_name TYPE ty_role-role_name,
             left_kind TYPE ty_role-role_kind,
             right_kind TYPE ty_role-role_kind,
             status TYPE c LENGTH 10,
           END OF ty_row,
           ty_rows TYPE SORTED TABLE OF ty_row WITH UNIQUE KEY role_name.
    CLASS-METHODS compare IMPORTING it_left TYPE ty_roles it_right TYPE ty_roles
                          RETURNING VALUE(rt_rows) TYPE ty_rows.
ENDCLASS.

CLASS lcl_compare IMPLEMENTATION.
  METHOD compare.
    LOOP AT it_left INTO DATA(ls_left).
      INSERT VALUE #( role_name = ls_left-role_name left_kind = ls_left-role_kind
                      status = 'LEFT ONLY' ) INTO TABLE rt_rows.
    ENDLOOP.
    LOOP AT it_right INTO DATA(ls_right).
      READ TABLE rt_rows ASSIGNING FIELD-SYMBOL(<ls_row>)
        WITH TABLE KEY role_name = ls_right-role_name.
      IF sy-subrc <> 0.
        INSERT VALUE #( role_name = ls_right-role_name right_kind = ls_right-role_kind
                        status = 'RIGHT ONLY' ) INTO TABLE rt_rows.
        CONTINUE.
      ENDIF.
      <ls_row>-right_kind = ls_right-role_kind.
      IF <ls_row>-left_kind = <ls_row>-right_kind.
        <ls_row>-status = 'MATCH'.
      ELSE.
        <ls_row>-status = 'DIFFERENT'.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_compare DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS compares_clients FOR TESTING.
    METHODS changed_role_kind FOR TESTING.
    METHODS empty_input FOR TESTING.
ENDCLASS.

CLASS ltc_compare IMPLEMENTATION.
  METHOD compares_clients.
    DATA(lo_search) = NEW lcl_search( NEW lcl_demo( ) ).
    DATA(lt_dev) = lo_search->find( iv_system = 'DEV' iv_client = '100' ).
    DATA(lt_qas) = lo_search->find( iv_system = 'QAS' iv_client = '100' ).
    DATA(lt_result) = lcl_compare=>compare( it_left = lt_dev it_right = lt_qas ).
    cl_abap_unit_assert=>assert_equals(
      act = lt_result[ role_name = 'DEMO_READER' ]-status exp = 'MATCH' ).
    cl_abap_unit_assert=>assert_equals(
      act = lt_result[ role_name = 'DEMO_TEAM' ]-status exp = 'LEFT ONLY' ).
    lt_result = lcl_compare=>compare( it_left = lt_qas it_right = lt_dev ).
    cl_abap_unit_assert=>assert_equals(
      act = lt_result[ role_name = 'DEMO_TEAM' ]-status exp = 'RIGHT ONLY' ).
  ENDMETHOD.

  METHOD changed_role_kind.
    DATA(lt_result) = lcl_compare=>compare(
      it_left = VALUE #( ( role_name = 'DEMO_ROLE' role_kind = 'SINGLE' ) )
      it_right = VALUE #( ( role_name = 'DEMO_ROLE' role_kind = 'COMPOSITE' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = lt_result[ 1 ]-status exp = 'DIFFERENT' ).
  ENDMETHOD.

  METHOD empty_input.
    cl_abap_unit_assert=>assert_initial(
      lcl_compare=>compare( it_left = VALUE #( ) it_right = VALUE #( ) ) ).
  ENDMETHOD.
ENDCLASS.

CLASS ltc_search DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS exact_role FOR TESTING.
    METHODS client_isolation FOR TESTING.
    METHODS missing_role FOR TESTING.
    METHODS all_roles FOR TESTING.
ENDCLASS.
CLASS ltc_search IMPLEMENTATION.
  METHOD exact_role.
    DATA(lo_search) = NEW lcl_search( NEW lcl_demo( ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( lo_search->find( iv_role = 'DEMO_READER' ) ) exp = 3 ).
  ENDMETHOD.
  METHOD client_isolation.
    DATA(lo_search) = NEW lcl_search( NEW lcl_demo( ) ).
    DATA(lt_roles) = lo_search->find( iv_system = 'DEV' iv_client = '200' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_roles ) exp = 1 ).
    READ TABLE lt_roles INDEX 1 INTO DATA(ls_role).
    cl_abap_unit_assert=>assert_equals( act = ls_role-client_id exp = '200' ).
    cl_abap_unit_assert=>assert_equals( act = ls_role-system_id exp = 'DEV' ).
  ENDMETHOD.
  METHOD missing_role.
    DATA(lo_search) = NEW lcl_search( NEW lcl_demo( ) ).
    cl_abap_unit_assert=>assert_initial( lo_search->find( iv_role = 'DEMO' ) ).
  ENDMETHOD.
  METHOD all_roles.
    DATA(lo_search) = NEW lcl_search( NEW lcl_demo( ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( lo_search->find( ) ) exp = 4 ).
  ENDMETHOD.
ENDCLASS.

PARAMETERS: p_sys TYPE c LENGTH 3,
            p_clnt TYPE c LENGTH 3,
            p_role TYPE c LENGTH 30,
            p_cmp AS CHECKBOX,
            p_rsys TYPE c LENGTH 3,
            p_rclnt TYPE c LENGTH 3.

START-OF-SELECTION.
  DATA(lo_search) = NEW lcl_search( NEW lcl_demo( ) ).
  IF p_cmp = abap_true.
    IF p_sys IS INITIAL OR p_rsys IS INITIAL
       OR strlen( p_clnt ) <> 3 OR p_clnt CN '0123456789'
       OR strlen( p_rclnt ) <> 3 OR p_rclnt CN '0123456789'.
      MESSAGE 'Enter both systems and three-digit clients' TYPE 'E'.
    ENDIF.
    DATA(lt_left) = lo_search->find( iv_system = p_sys iv_client = CONV #( p_clnt ) ).
    DATA(lt_right) = lo_search->find( iv_system = p_rsys iv_client = CONV #( p_rclnt ) ).
    IF lt_left IS INITIAL OR lt_right IS INITIAL.
      MESSAGE 'Unknown system/client in synthetic inventory' TYPE 'E'.
    ENDIF.
    IF p_role IS NOT INITIAL.
      DELETE lt_left WHERE role_name <> p_role.
      DELETE lt_right WHERE role_name <> p_role.
    ENDIF.
    DATA lt_rows TYPE STANDARD TABLE OF lcl_compare=>ty_row WITH EMPTY KEY.
    lt_rows = lcl_compare=>compare( it_left = lt_left it_right = lt_right ).
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_compare_alv)
                                CHANGING t_table = lt_rows ).
        DATA(lv_header) = CONV lvc_title(
          |Demo roles: { p_sys }/{ p_clnt } vs { p_rsys }/{ p_rclnt }| ).
        lo_compare_alv->get_display_settings( )->set_list_header( lv_header ).
        lo_compare_alv->get_functions( )->set_all( abap_true ).
        lo_compare_alv->display( ).
      CATCH cx_salv_msg INTO DATA(lx_compare_error).
        MESSAGE lx_compare_error->get_text( ) TYPE 'E'.
    ENDTRY.
    RETURN.
  ENDIF.
  DATA lt_result TYPE ty_roles.
  IF p_clnt IS INITIAL.
    lt_result = lo_search->find( iv_system = p_sys iv_role = p_role ).
  ELSE.
    IF strlen( p_clnt ) <> 3 OR p_clnt CN '0123456789'.
      MESSAGE 'Enter a three-digit client' TYPE 'E'.
    ENDIF.
    lt_result = lo_search->find( iv_system = p_sys iv_client = CONV #( p_clnt ) iv_role = p_role ).
  ENDIF.
  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_alv)
                             CHANGING t_table = lt_result ).
      lo_alv->get_display_settings( )->set_list_header( 'BasisDesk - synthetic demo only' ).
      lo_alv->get_functions( )->set_all( abap_true ).
      lo_alv->display( ).
    CATCH cx_salv_msg INTO DATA(lx_error).
      MESSAGE lx_error->get_text( ) TYPE 'E'.
  ENDTRY.

