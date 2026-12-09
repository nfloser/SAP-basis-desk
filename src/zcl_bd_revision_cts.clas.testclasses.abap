CLASS ltc_revision_cts DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mo_review TYPE REF TO zcl_bd_basket_review.
    DATA mo_basket TYPE REF TO zcl_bd_change_basket.
    DATA mo_demo TYPE REF TO zcl_bd_demo_provider.
    DATA mt_requests TYPE zif_bd_types=>ty_requests.
    DATA mt_objects TYPE zif_bd_types=>ty_cts_objects.
    DATA mt_imports TYPE zif_bd_types=>ty_imports.
    METHODS setup.
    METHODS submit.
    METHODS inspect RETURNING VALUE(rt_rows) TYPE zcl_bd_revision_cts=>ty_rows.
    METHODS exact_scope FOR TESTING.
    METHODS missing_composite FOR TESTING.
    METHODS wrong_composite_kind FOR TESTING.
    METHODS ambiguous_request FOR TESTING.
    METHODS orphan_deletion FOR TESTING.
    METHODS wrong_new_role FOR TESTING.
    METHODS foreign_scope FOR TESTING.
    METHODS blocked_revision FOR TESTING.
    METHODS missing_revision FOR TESTING.
    METHODS independent_of_decision FOR TESTING.
    METHODS historical_revision FOR TESTING.
    METHODS empty_revision FOR TESTING.
    METHODS unbound_archive FOR TESTING.
ENDCLASS.
CLASS ltc_revision_cts IMPLEMENTATION.
  METHOD setup.
    mo_demo = NEW zcl_bd_demo_provider( ).
    mo_review = NEW zcl_bd_basket_review( ).
    mo_basket = NEW zcl_bd_change_basket( ).
    mt_requests = mo_demo->zif_bd_inventory~list_requests( ).
    mt_objects = mo_demo->zif_bd_inventory~list_cts_objects( ).
    mt_imports = mo_demo->zif_bd_inventory~list_imports( ).
    mo_basket->stage( VALUE #( system_id = 'DEV' client_id = '100'
      old_role = 'DEMO_READER' new_role = 'DEMO_NEW' key_date = '20260101' ) ).
  ENDMETHOD.
  METHOD submit.
    mo_review->submit( it_items = mo_basket->entries( )
      it_preview = mo_basket->preview( it_roles = mo_demo->zif_bd_inventory~list_roles( )
        it_links = mo_demo->zif_bd_inventory~list_memberships( )
        it_assignments = mo_demo->zif_bd_inventory~list_assignments( ) ) ).
  ENDMETHOD.
  METHOD inspect.
    rt_rows = zcl_bd_revision_cts=>inspect( io_review = mo_review iv_revision = 1
      it_requests = mt_requests it_objects = mt_objects it_imports = mt_imports ).
  ENDMETHOD.
  METHOD exact_scope.
    submit( ).
    DATA(lt_rows) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'MANUAL' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 2 ]-status exp = 'BLOCKED' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-request_id exp = 'DEVK900002' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-revision exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-item_id exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-key_date exp = '20260101' ).
  ENDMETHOD.
  METHOD missing_composite.
    submit( ).
    DELETE mt_objects WHERE role_name = 'DEMO_TEAM'.
    DATA(lt_rows) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 2 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.
  METHOD wrong_composite_kind.
    submit( ).
    mt_objects[ system_id = 'DEV' client_id = '100' request_id = 'DEVK900001'
      role_name = 'DEMO_TEAM' ]-object_kind = 'SINGLE'.
    DATA(lt_rows) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.
  METHOD ambiguous_request.
    submit( ).
    INSERT VALUE #( system_id = 'DEV' client_id = '100' request_id = 'DEVK900099'
      purpose = 'DELETE' release_status = 'RELEASED' predecessor = 'DEVK900001' ) INTO TABLE mt_requests.
    INSERT VALUE #( system_id = 'DEV' client_id = '100' request_id = 'DEVK900099'
      role_name = 'DEMO_READER' object_kind = 'SINGLE' intention = 'DELETE' ) INTO TABLE mt_objects.
    DATA(lt_rows) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
    cl_abap_unit_assert=>assert_initial( lt_rows[ 1 ]-request_id ).
  ENDMETHOD.
  METHOD orphan_deletion.
    submit( ).
    INSERT VALUE #( system_id = 'DEV' client_id = '100' request_id = 'DEVK900099'
      role_name = 'DEMO_READER' object_kind = 'SINGLE' intention = 'DELETE' ) INTO TABLE mt_objects.
    DATA(lt_rows) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.
  METHOD wrong_new_role.
    mo_basket->clear( ).
    mo_basket->stage( VALUE #( system_id = 'DEV' client_id = '100'
      old_role = 'DEMO_READER' new_role = 'DEMO_OTHER' key_date = '20260101' ) ).
    submit( ).
    DATA(lt_rows) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.
  METHOD foreign_scope.
    mo_basket->stage( VALUE #( system_id = 'DEV' client_id = '200'
      old_role = 'DEMO_READER' new_role = 'DEMO_NEW' key_date = '20260101' ) ).
    submit( ).
    DATA(lt_rows) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 3 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 3 ]-client_id exp = '200' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 3 ]-status exp = 'BLOCKED' ).
    cl_abap_unit_assert=>assert_initial( lt_rows[ 3 ]-request_id ).
  ENDMETHOD.
  METHOD blocked_revision.
    mo_basket->clear( ).
    mo_basket->stage( VALUE #( system_id = 'DEV' client_id = '100'
      old_role = 'DEMO_READER' new_role = 'DEMO_TEAM' key_date = '20260101' ) ).
    submit( ).
    DATA(lt_rows) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-submission_state exp = 'BLOCKED' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
    cl_abap_unit_assert=>assert_initial( lt_rows[ 1 ]-request_id ).
  ENDMETHOD.
  METHOD missing_revision.
    DATA(lt_rows) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.
  METHOD historical_revision.
    submit( ).
    DATA(lt_before) = inspect( ).
    mo_basket->clear( ).
    mo_basket->stage( VALUE #( system_id = 'DEV' client_id = '100'
      old_role = 'DEMO_READER' new_role = 'DEMO_OTHER' key_date = '20260101' ) ).
    submit( ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->revision_count( ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = inspect( ) exp = lt_before ).
    DATA(lt_next) = zcl_bd_revision_cts=>inspect( io_review = mo_review iv_revision = 2
      it_requests = mt_requests it_objects = mt_objects it_imports = mt_imports ).
    cl_abap_unit_assert=>assert_equals( act = lt_next[ 1 ]-status exp = 'BLOCKED' ).
    cl_abap_unit_assert=>assert_equals( act = lt_next[ 1 ]-revision exp = 2 ).
  ENDMETHOD.
  METHOD empty_revision.
    mo_basket->clear( ).
    submit( ).
    DATA(lt_rows) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-submission_state exp = 'BLOCKED' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.
  METHOD unbound_archive.
    CLEAR mo_review.
    DATA(lt_rows) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.
  METHOD independent_of_decision.
    submit( ).
    DATA(lt_before) = inspect( ).
    DATA(ls_rev) = mo_review->revision( 1 ).
    mo_review->decide( it_items = ls_rev-items it_preview = ls_rev-preview
      iv_actor = 'DEMO_REVIEW' iv_decision = 'R' iv_reason = 'Fictional rejection' ).
    cl_abap_unit_assert=>assert_equals( act = inspect( ) exp = lt_before ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->state( ) exp = 'DEMO_REJECTED' ).
  ENDMETHOD.
ENDCLASS.
