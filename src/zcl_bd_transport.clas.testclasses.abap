CLASS ltc_transport DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mt_requests TYPE zif_bd_types=>ty_requests.
    DATA mt_objects TYPE zif_bd_types=>ty_cts_objects.
    DATA mt_imports TYPE zif_bd_types=>ty_imports.
    METHODS setup.
    METHODS overview_all FOR TESTING.
    METHODS exact_scope FOR TESTING.
    METHODS object_lookup FOR TESTING.
    METHODS expected_gates FOR TESTING.
    METHODS missing_predecessor FOR TESTING.
    METHODS missing_old_object FOR TESTING.
    METHODS missing_new_object FOR TESTING.
    METHODS wrong_target_client FOR TESTING.
    METHODS failed_creation FOR TESTING.
    METHODS prior_target_pending FOR TESTING.
    METHODS open_request FOR TESTING.
    METHODS unknown_request FOR TESTING.
    METHODS missing_route FOR TESTING.
    METHODS duplicate_route_pos FOR TESTING.
    METHODS unknown_import_status FOR TESTING.
    METHODS wrong_object_intention FOR TESTING.
    METHODS failed_deletion FOR TESTING.
    METHODS check_demo RETURNING VALUE(rt_rows) TYPE zcl_bd_transport=>ty_checks.
ENDCLASS.

CLASS ltc_transport IMPLEMENTATION.
  METHOD setup.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    mt_requests = lo_demo->zif_bd_inventory~list_requests( ).
    mt_objects = lo_demo->zif_bd_inventory~list_cts_objects( ).
    mt_imports = lo_demo->zif_bd_inventory~list_imports( ).
  ENDMETHOD.

  METHOD check_demo.
    rt_rows = zcl_bd_transport=>check_delete(
      it_requests = mt_requests it_objects = mt_objects it_imports = mt_imports
      iv_system = 'DEV' iv_client = '100' iv_request = 'DEVK900002'
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' ).
  ENDMETHOD.

  METHOD overview_all.
    DATA(lt_rows) = zcl_bd_transport=>overview( it_requests = mt_requests it_imports = mt_imports ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 5 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 5 ]-import_status exp = 'NO_RECORD' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-import_status exp = 'IMPORTED' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 2 ]-import_status exp = 'PENDING' ).
  ENDMETHOD.

  METHOD exact_scope.
    DATA(lt_rows) = zcl_bd_transport=>overview(
      it_requests = mt_requests it_imports = mt_imports
      iv_system = 'DEV' iv_client = '200' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-request_id exp = 'DEVK900003' ).
    cl_abap_unit_assert=>assert_initial( zcl_bd_transport=>overview(
      it_requests = mt_requests it_imports = mt_imports
      iv_system = 'DEV' iv_client = '000' ) ).
  ENDMETHOD.

  METHOD object_lookup.
    DATA(lt_rows) = zcl_bd_transport=>objects(
      it_objects = mt_objects iv_system = 'DEV' iv_client = '100'
      iv_request = 'DEVK900001' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 2 ).
    lt_rows = zcl_bd_transport=>objects( it_objects = mt_objects iv_role = 'DEMO_READER' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-intention exp = 'DELETE' ).
  ENDMETHOD.

  METHOD expected_gates.
    DATA(lt_rows) = check_demo( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-target_system exp = 'QAS' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'MANUAL' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 2 ]-target_system exp = 'PRD' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 2 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD missing_predecessor.
    DELETE mt_requests WHERE request_id = 'DEVK900001'.
    INSERT VALUE #( system_id = 'DEV' client_id = '200' request_id = 'DEVK900001'
      purpose = 'CREATE' release_status = 'RELEASED' ) INTO TABLE mt_requests.
    DATA(lt_rows) = check_demo( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD missing_old_object.
    DELETE mt_objects WHERE request_id = 'DEVK900002'.
    DATA(lt_rows) = check_demo( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD missing_new_object.
    DELETE mt_objects WHERE request_id = 'DEVK900001' AND role_name = 'DEMO_NEW'.
    DATA(lt_rows) = check_demo( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD wrong_target_client.
    DELETE mt_imports WHERE request_id = 'DEVK900001' AND target_system = 'QAS'.
    INSERT VALUE #( system_id = 'DEV' client_id = '100' request_id = 'DEVK900001'
      target_system = 'QAS' target_client = '200' route_pos = 1 import_status = 'IMPORTED' )
      INTO TABLE mt_imports.
    DATA(lt_rows) = check_demo( ).
    LOOP AT lt_rows INTO DATA(ls_row).
      cl_abap_unit_assert=>assert_equals( act = ls_row-status exp = 'BLOCKED' ).
    ENDLOOP.
  ENDMETHOD.

  METHOD failed_creation.
    LOOP AT mt_imports ASSIGNING FIELD-SYMBOL(<ls_import>)
      WHERE request_id = 'DEVK900001' AND target_system = 'QAS'.
      <ls_import>-import_status = 'FAILED'.
    ENDLOOP.
    DATA(lt_rows) = check_demo( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD prior_target_pending.
    LOOP AT mt_imports ASSIGNING FIELD-SYMBOL(<ls_import>)
      WHERE request_id = 'DEVK900001' AND target_system = 'PRD'.
      <ls_import>-import_status = 'IMPORTED'.
    ENDLOOP.
    DATA(lt_rows) = check_demo( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 2 ]-status exp = 'BLOCKED' ).
    LOOP AT mt_imports ASSIGNING <ls_import>
      WHERE request_id = 'DEVK900002' AND target_system = 'QAS'.
      <ls_import>-import_status = 'IMPORTED'.
    ENDLOOP.
    lt_rows = check_demo( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 2 ]-status exp = 'MANUAL' ).
  ENDMETHOD.

  METHOD open_request.
    LOOP AT mt_requests ASSIGNING FIELD-SYMBOL(<ls_request>) WHERE request_id = 'DEVK900001'.
      <ls_request>-release_status = 'OPEN'.
    ENDLOOP.
    DATA(lt_rows) = check_demo( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD missing_route.
    DELETE mt_imports WHERE request_id = 'DEVK900002'.
    DATA(lt_rows) = check_demo( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD duplicate_route_pos.
    LOOP AT mt_imports ASSIGNING FIELD-SYMBOL(<ls_import>)
      WHERE request_id = 'DEVK900002' AND target_system = 'PRD'.
      <ls_import>-route_pos = 1.
    ENDLOOP.
    DATA(lt_rows) = check_demo( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 2 ).
    LOOP AT lt_rows INTO DATA(ls_row).
      cl_abap_unit_assert=>assert_equals( act = ls_row-status exp = 'BLOCKED' ).
    ENDLOOP.
  ENDMETHOD.

  METHOD unknown_import_status.
    LOOP AT mt_imports ASSIGNING FIELD-SYMBOL(<ls_import>)
      WHERE request_id = 'DEVK900001' AND target_system = 'QAS'.
      <ls_import>-import_status = 'UNEXPECTED'.
    ENDLOOP.
    DATA(lt_overview) = zcl_bd_transport=>overview(
      it_requests = mt_requests it_imports = mt_imports iv_request = 'DEVK900001' ).
    cl_abap_unit_assert=>assert_equals( act = lt_overview[ 1 ]-import_status exp = 'UNKNOWN' ).
    DATA(lt_rows) = check_demo( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD wrong_object_intention.
    LOOP AT mt_objects ASSIGNING FIELD-SYMBOL(<ls_object>)
      WHERE request_id = 'DEVK900002' AND role_name = 'DEMO_READER'.
      <ls_object>-intention = 'UPSERT'.
    ENDLOOP.
    DATA(lt_rows) = check_demo( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD failed_deletion.
    LOOP AT mt_imports ASSIGNING FIELD-SYMBOL(<ls_import>)
      WHERE request_id = 'DEVK900002' AND target_system = 'QAS'.
      <ls_import>-import_status = 'FAILED'.
    ENDLOOP.
    DATA(lt_rows) = check_demo( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD unknown_request.
    DATA(lt_rows) = zcl_bd_transport=>check_delete(
      it_requests = mt_requests it_objects = mt_objects it_imports = mt_imports
      iv_system = 'DEV' iv_client = '200' iv_request = 'DEVK900002'
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.
ENDCLASS.
