REPORT zbd_explorer.

TYPES: BEGIN OF ty_role,
         system_id TYPE c LENGTH 3,
         client_id TYPE n LENGTH 3,
         role_name TYPE c LENGTH 30,
         role_kind TYPE c LENGTH 12,
       END OF ty_role,
       ty_roles TYPE STANDARD TABLE OF ty_role WITH EMPTY KEY.

TYPES: BEGIN OF ty_membership,
         system_id TYPE ty_role-system_id,
         client_id TYPE ty_role-client_id,
         composite_name TYPE ty_role-role_name,
         member_name TYPE ty_role-role_name,
       END OF ty_membership,
       ty_memberships TYPE SORTED TABLE OF ty_membership
         WITH UNIQUE KEY system_id client_id composite_name member_name.

TYPES: BEGIN OF ty_assignment,
         system_id TYPE ty_role-system_id,
         client_id TYPE ty_role-client_id,
         user_name TYPE c LENGTH 12,
         role_name TYPE ty_role-role_name,
         valid_from TYPE d,
         valid_to TYPE d,
         origin TYPE c LENGTH 12,
       END OF ty_assignment,
       ty_assignments TYPE SORTED TABLE OF ty_assignment WITH UNIQUE KEY
         system_id client_id user_name role_name valid_from valid_to origin.

TYPES: BEGIN OF ty_request,
         system_id TYPE ty_role-system_id,
         client_id TYPE ty_role-client_id,
         request_id TYPE c LENGTH 10,
         purpose TYPE c LENGTH 8,
         release_status TYPE c LENGTH 10,
         predecessor TYPE c LENGTH 10,
       END OF ty_request,
       ty_requests TYPE SORTED TABLE OF ty_request
         WITH UNIQUE KEY system_id client_id request_id.

TYPES: BEGIN OF ty_cts_object,
         system_id TYPE ty_role-system_id,
         client_id TYPE ty_role-client_id,
         request_id TYPE ty_request-request_id,
         role_name TYPE ty_role-role_name,
         object_kind TYPE ty_role-role_kind,
         intention TYPE c LENGTH 8,
       END OF ty_cts_object,
       ty_cts_objects TYPE SORTED TABLE OF ty_cts_object
         WITH UNIQUE KEY system_id client_id request_id role_name.

TYPES: BEGIN OF ty_import,
         system_id TYPE ty_role-system_id,
         client_id TYPE ty_role-client_id,
         request_id TYPE ty_request-request_id,
         target_system TYPE ty_role-system_id,
         target_client TYPE ty_role-client_id,
         route_pos TYPE i,
         import_status TYPE c LENGTH 10,
       END OF ty_import,
       ty_imports TYPE SORTED TABLE OF ty_import
         WITH UNIQUE KEY system_id client_id request_id target_system target_client.

INTERFACE lif_inventory.
  METHODS list_roles RETURNING VALUE(rt_roles) TYPE ty_roles.
  METHODS list_memberships RETURNING VALUE(rt_links) TYPE ty_memberships.
  METHODS list_assignments RETURNING VALUE(rt_assignments) TYPE ty_assignments.
  METHODS list_requests RETURNING VALUE(rt_requests) TYPE ty_requests.
  METHODS list_cts_objects RETURNING VALUE(rt_objects) TYPE ty_cts_objects.
  METHODS list_imports RETURNING VALUE(rt_imports) TYPE ty_imports.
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
      ( system_id = 'QAS' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'QAS' client_id = '100' role_name = 'DEMO_REVIEW' role_kind = 'COMPOSITE' ) ).
  ENDMETHOD.
  METHOD lif_inventory~list_memberships.
    rt_links = VALUE #(
      ( system_id = 'DEV' client_id = '100' composite_name = 'DEMO_TEAM' member_name = 'DEMO_READER' )
      ( system_id = 'QAS' client_id = '100' composite_name = 'DEMO_REVIEW' member_name = 'DEMO_READER' ) ).
  ENDMETHOD.
  METHOD lif_inventory~list_assignments.
    rt_assignments = VALUE #(
      ( system_id = 'DEV' client_id = '100' user_name = 'DEMO_USER01'
        role_name = 'DEMO_READER' valid_from = '20250101' valid_to = '99991231' origin = 'DIRECT' )
      ( system_id = 'DEV' client_id = '100' user_name = 'DEMO_USER02'
        role_name = 'DEMO_TEAM' valid_from = '20250101' valid_to = '99991231' origin = 'DIRECT' )
      ( system_id = 'DEV' client_id = '100' user_name = 'DEMO_USER02'
        role_name = 'DEMO_READER' valid_from = '20250101' valid_to = '99991231' origin = 'COMPOSITE' )
      ( system_id = 'DEV' client_id = '200' user_name = 'DEMO_USER01'
        role_name = 'DEMO_READER' valid_from = '20200101' valid_to = '20241231' origin = 'DIRECT' )
      ( system_id = 'QAS' client_id = '100' user_name = 'DEMO_USER01'
        role_name = 'DEMO_READER' valid_from = '20250101' valid_to = '99991231' origin = 'DIRECT' ) ).
  ENDMETHOD.
  METHOD lif_inventory~list_requests.
    rt_requests = VALUE #(
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900001'
        purpose = 'CREATE' release_status = 'RELEASED' )
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900002'
        purpose = 'DELETE' release_status = 'RELEASED' predecessor = 'DEVK900001' )
      ( system_id = 'DEV' client_id = '200' request_id = 'DEVK900003'
        purpose = 'CREATE' release_status = 'OPEN' ) ).
  ENDMETHOD.
  METHOD lif_inventory~list_cts_objects.
    rt_objects = VALUE #(
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900001'
        role_name = 'DEMO_NEW' object_kind = 'SINGLE' intention = 'UPSERT' )
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900001'
        role_name = 'DEMO_TEAM' object_kind = 'COMPOSITE' intention = 'UPSERT' )
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900002'
        role_name = 'DEMO_READER' object_kind = 'SINGLE' intention = 'DELETE' )
      ( system_id = 'DEV' client_id = '200' request_id = 'DEVK900003'
        role_name = 'DEMO_OTHER' object_kind = 'SINGLE' intention = 'UPSERT' ) ).
  ENDMETHOD.
  METHOD lif_inventory~list_imports.
    rt_imports = VALUE #(
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900001'
        target_system = 'QAS' target_client = '100' route_pos = 1 import_status = 'IMPORTED' )
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900001'
        target_system = 'PRD' target_client = '100' route_pos = 2 import_status = 'PENDING' )
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900002'
        target_system = 'QAS' target_client = '100' route_pos = 1 import_status = 'PENDING' )
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900002'
        target_system = 'PRD' target_client = '100' route_pos = 2 import_status = 'PENDING' ) ).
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
    cl_abap_unit_assert=>assert_equals( act = lines( lo_search->find( ) ) exp = 5 ).
  ENDMETHOD.
ENDCLASS.

CLASS lcl_memberships DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_row,
             system_id TYPE ty_role-system_id,
             client_id TYPE ty_role-client_id,
             composite_name TYPE ty_role-role_name,
             member_name TYPE ty_role-role_name,
             parent_status TYPE c LENGTH 12,
             member_status TYPE c LENGTH 12,
           END OF ty_row,
           ty_rows TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.
    CLASS-METHODS find IMPORTING it_roles TYPE ty_roles
                                 it_links TYPE ty_memberships
                                 iv_role TYPE ty_role-role_name
                                 iv_reverse TYPE abap_bool
                                 iv_system TYPE ty_role-system_id OPTIONAL
                                 iv_client TYPE ty_role-client_id OPTIONAL
                       RETURNING VALUE(rt_rows) TYPE ty_rows.
ENDCLASS.

CLASS lcl_memberships IMPLEMENTATION.
  METHOD find.
    IF iv_role IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT it_links INTO DATA(ls_link).
      IF iv_system IS NOT INITIAL AND ls_link-system_id <> iv_system.
        CONTINUE.
      ENDIF.
      IF iv_client IS SUPPLIED AND ls_link-client_id <> iv_client.
        CONTINUE.
      ENDIF.
      IF iv_reverse = abap_true.
        IF ls_link-member_name <> iv_role.
          CONTINUE.
        ENDIF.
      ELSEIF ls_link-composite_name <> iv_role.
        CONTINUE.
      ENDIF.

      DATA(ls_row) = CORRESPONDING ty_row( ls_link ).
      READ TABLE it_roles INTO DATA(ls_parent) WITH KEY
        system_id = ls_link-system_id client_id = ls_link-client_id
        role_name = ls_link-composite_name.
      IF sy-subrc <> 0.
        ls_row-parent_status = 'MISSING'.
      ELSEIF ls_parent-role_kind <> 'COMPOSITE'.
        ls_row-parent_status = 'WRONG_KIND'.
      ELSE.
        ls_row-parent_status = 'OK'.
      ENDIF.
      READ TABLE it_roles INTO DATA(ls_member) WITH KEY
        system_id = ls_link-system_id client_id = ls_link-client_id
        role_name = ls_link-member_name.
      IF sy-subrc <> 0.
        ls_row-member_status = 'MISSING'.
      ELSEIF ls_member-role_kind <> 'SINGLE'.
        ls_row-member_status = 'WRONG_KIND'.
      ELSE.
        ls_row-member_status = 'OK'.
      ENDIF.
      APPEND ls_row TO rt_rows.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_memberships DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS reverse_global FOR TESTING.
    METHODS scope_isolation FOR TESTING.
    METHODS forward_members FOR TESTING.
    METHODS exact_no_match FOR TESTING.
    METHODS dangling_references FOR TESTING.
    METHODS incorrect_kinds FOR TESTING.
    METHODS explicit_client_zero FOR TESTING.
ENDCLASS.

CLASS ltc_memberships IMPLEMENTATION.
  METHOD reverse_global.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_rows) = lcl_memberships=>find(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = lo_demo->lif_inventory~list_memberships( )
      iv_role = 'DEMO_READER' iv_reverse = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-system_id exp = 'DEV' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 2 ]-system_id exp = 'QAS' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-parent_status exp = 'OK' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-member_status exp = 'OK' ).
  ENDMETHOD.
  METHOD scope_isolation.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_rows) = lcl_memberships=>find(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = lo_demo->lif_inventory~list_memberships( )
      iv_role = 'DEMO_READER' iv_reverse = abap_true
      iv_system = 'QAS' iv_client = '100' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-composite_name exp = 'DEMO_REVIEW' ).
    cl_abap_unit_assert=>assert_initial( lcl_memberships=>find(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = lo_demo->lif_inventory~list_memberships( )
      iv_role = 'DEMO_READER' iv_reverse = abap_true
      iv_system = 'DEV' iv_client = '200' ) ).
  ENDMETHOD.
  METHOD forward_members.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_rows) = lcl_memberships=>find(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = lo_demo->lif_inventory~list_memberships( )
      iv_role = 'DEMO_TEAM' iv_reverse = abap_false ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-member_name exp = 'DEMO_READER' ).
  ENDMETHOD.
  METHOD exact_no_match.
    DATA(lo_demo) = NEW lcl_demo( ).
    cl_abap_unit_assert=>assert_initial( lcl_memberships=>find(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = lo_demo->lif_inventory~list_memberships( )
      iv_role = 'DEMO_READ' iv_reverse = abap_true ) ).
    cl_abap_unit_assert=>assert_initial( lcl_memberships=>find(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = VALUE #( ) iv_role = 'DEMO_READER' iv_reverse = abap_true ) ).
  ENDMETHOD.
  METHOD dangling_references.
    DATA(lt_rows) = lcl_memberships=>find(
      it_roles = VALUE #( ( system_id = 'QAS' client_id = '100'
                            role_name = 'DEMO_TEAM' role_kind = 'COMPOSITE' )
                          ( system_id = 'DEV' client_id = '200'
                            role_name = 'DEMO_READER' role_kind = 'SINGLE' ) )
      it_links = VALUE #( ( system_id = 'DEV' client_id = '100'
                            composite_name = 'DEMO_TEAM' member_name = 'DEMO_READER' ) )
      iv_role = 'DEMO_READER' iv_reverse = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-parent_status exp = 'MISSING' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-member_status exp = 'MISSING' ).
  ENDMETHOD.
  METHOD incorrect_kinds.
    DATA(lt_rows) = lcl_memberships=>find(
      it_roles = VALUE #( ( system_id = 'DEV' client_id = '100'
                            role_name = 'DEMO_TEAM' role_kind = 'SINGLE' )
                          ( system_id = 'DEV' client_id = '100'
                            role_name = 'DEMO_READER' role_kind = 'COMPOSITE' ) )
      it_links = VALUE #( ( system_id = 'DEV' client_id = '100'
                            composite_name = 'DEMO_TEAM' member_name = 'DEMO_READER' ) )
      iv_role = 'DEMO_TEAM' iv_reverse = abap_false ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-parent_status exp = 'WRONG_KIND' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-member_status exp = 'WRONG_KIND' ).
  ENDMETHOD.
  METHOD explicit_client_zero.
    DATA(lt_rows) = lcl_memberships=>find(
      it_roles = VALUE #( )
      it_links = VALUE #( ( system_id = 'DEV' client_id = '000'
                            composite_name = 'DEMO_TEAM' member_name = 'DEMO_READER' )
                          ( system_id = 'DEV' client_id = '100'
                            composite_name = 'DEMO_TEAM' member_name = 'DEMO_READER' ) )
      iv_role = 'DEMO_READER' iv_reverse = abap_true iv_system = 'DEV' iv_client = '000' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-client_id exp = '000' ).
  ENDMETHOD.
ENDCLASS.

CLASS lcl_assignments DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_row,
             system_id TYPE ty_role-system_id,
             client_id TYPE ty_role-client_id,
             user_name TYPE ty_assignment-user_name,
             role_name TYPE ty_role-role_name,
             valid_from TYPE d,
             valid_to TYPE d,
             origin TYPE ty_assignment-origin,
             validity TYPE c LENGTH 12,
             role_status TYPE c LENGTH 12,
           END OF ty_row,
           ty_rows TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.
    CLASS-METHODS valid_date IMPORTING iv_date TYPE d
                             RETURNING VALUE(rv_valid) TYPE abap_bool.
    CLASS-METHODS find IMPORTING it_roles TYPE ty_roles
                                 it_assignments TYPE ty_assignments
                                 iv_as_of TYPE d
                                 iv_user TYPE ty_assignment-user_name OPTIONAL
                                 iv_role TYPE ty_role-role_name OPTIONAL
                                 iv_system TYPE ty_role-system_id OPTIONAL
                                 iv_client TYPE ty_role-client_id OPTIONAL
                       RETURNING VALUE(rt_rows) TYPE ty_rows.
ENDCLASS.

CLASS lcl_assignments IMPLEMENTATION.
  METHOD valid_date.
    rv_valid = abap_false.
    IF iv_date IS INITIAL OR iv_date CN '0123456789'.
      RETURN.
    ENDIF.
    DATA lv_year TYPE i.
    DATA lv_month TYPE i.
    DATA lv_day TYPE i.
    DATA lv_max TYPE i.
    lv_year = iv_date(4).
    lv_month = iv_date+4(2).
    lv_day = iv_date+6(2).
    IF lv_year < 1 OR lv_month < 1 OR lv_month > 12 OR lv_day < 1.
      RETURN.
    ENDIF.
    CASE lv_month.
      WHEN 4 OR 6 OR 9 OR 11.
        lv_max = 30.
      WHEN 2.
        lv_max = 28.
        DATA(lv_mod400) = lv_year MOD 400.
        DATA(lv_mod100) = lv_year MOD 100.
        DATA(lv_mod4) = lv_year MOD 4.
        IF lv_mod400 = 0 OR ( lv_mod4 = 0 AND lv_mod100 <> 0 ).
          lv_max = 29.
        ENDIF.
      WHEN OTHERS.
        lv_max = 31.
    ENDCASE.
    rv_valid = xsdbool( lv_day <= lv_max ).
  ENDMETHOD.

  METHOD find.
    LOOP AT it_assignments INTO DATA(ls_assignment).
      IF iv_system IS NOT INITIAL AND ls_assignment-system_id <> iv_system.
        CONTINUE.
      ENDIF.
      IF iv_client IS SUPPLIED AND ls_assignment-client_id <> iv_client.
        CONTINUE.
      ENDIF.
      IF iv_user IS NOT INITIAL AND ls_assignment-user_name <> iv_user.
        CONTINUE.
      ENDIF.
      IF iv_role IS NOT INITIAL AND ls_assignment-role_name <> iv_role.
        CONTINUE.
      ENDIF.
      DATA(ls_row) = CORRESPONDING ty_row( ls_assignment ).
      IF valid_date( iv_as_of ) = abap_false.
        ls_row-validity = 'BAD_KEY_DATE'.
      ELSEIF valid_date( ls_assignment-valid_from ) = abap_false
          OR valid_date( ls_assignment-valid_to ) = abap_false
          OR ls_assignment-valid_from > ls_assignment-valid_to.
        ls_row-validity = 'INVALID'.
      ELSEIF iv_as_of < ls_assignment-valid_from.
        ls_row-validity = 'FUTURE'.
      ELSEIF iv_as_of > ls_assignment-valid_to.
        ls_row-validity = 'EXPIRED'.
      ELSE.
        ls_row-validity = 'ACTIVE'.
      ENDIF.
      READ TABLE it_roles TRANSPORTING NO FIELDS WITH KEY
        system_id = ls_assignment-system_id client_id = ls_assignment-client_id
        role_name = ls_assignment-role_name.
      IF sy-subrc = 0.
        ls_row-role_status = 'OK'.
      ELSE.
        ls_row-role_status = 'MISSING'.
      ENDIF.
      APPEND ls_row TO rt_rows.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_assignments DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS role_global FOR TESTING.
    METHODS scope_isolation FOR TESTING.
    METHODS user_and_role FOR TESTING.
    METHODS origins_preserved FOR TESTING.
    METHODS inclusive_dates FOR TESTING.
    METHODS invalid_dates FOR TESTING.
    METHODS invalid_endpoints FOR TESTING.
    METHODS empty_assignments FOR TESTING.
    METHODS missing_role FOR TESTING.
    METHODS client_zero FOR TESTING.
ENDCLASS.

CLASS ltc_assignments IMPLEMENTATION.
  METHOD role_global.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_rows) = lcl_assignments=>find(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_assignments = lo_demo->lif_inventory~list_assignments( )
      iv_as_of = '20260101' iv_role = 'DEMO_READER' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 4 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 3 ]-validity exp = 'EXPIRED' ).
    LOOP AT lt_rows INTO DATA(ls_row).
      cl_abap_unit_assert=>assert_equals( act = ls_row-role_status exp = 'OK' ).
    ENDLOOP.
  ENDMETHOD.

  METHOD scope_isolation.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_rows) = lcl_assignments=>find(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_assignments = lo_demo->lif_inventory~list_assignments( )
      iv_as_of = '20260101' iv_role = 'DEMO_READER'
      iv_system = 'QAS' iv_client = '100' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-system_id exp = 'QAS' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-client_id exp = '100' ).
  ENDMETHOD.

  METHOD user_and_role.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_rows) = lcl_assignments=>find(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_assignments = lo_demo->lif_inventory~list_assignments( )
      iv_as_of = '20260101' iv_user = 'DEMO_USER02' iv_role = 'DEMO_READER' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-origin exp = 'COMPOSITE' ).
    cl_abap_unit_assert=>assert_initial( lcl_assignments=>find(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_assignments = lo_demo->lif_inventory~list_assignments( )
      iv_as_of = '20260101' iv_user = 'DEMO_USER' ) ).
  ENDMETHOD.

  METHOD origins_preserved.
    DATA(lt_rows) = lcl_assignments=>find(
      it_roles = VALUE #( )
      it_assignments = VALUE #(
        ( system_id = 'DEV' client_id = '100' user_name = 'DEMO_USER01'
          role_name = 'DEMO_READER' valid_from = '20250101' valid_to = '99991231' origin = 'DIRECT' )
        ( system_id = 'DEV' client_id = '100' user_name = 'DEMO_USER01'
          role_name = 'DEMO_READER' valid_from = '20250101' valid_to = '99991231' origin = 'COMPOSITE' ) )
      iv_as_of = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-origin exp = 'COMPOSITE' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 2 ]-origin exp = 'DIRECT' ).
  ENDMETHOD.

  METHOD inclusive_dates.
    DATA(lt_assignments) = VALUE ty_assignments(
      ( valid_from = '20260101' valid_to = '20260131' ) ).
    DATA(lt_rows) = lcl_assignments=>find(
      it_roles = VALUE #( ) it_assignments = lt_assignments iv_as_of = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-validity exp = 'ACTIVE' ).
    lt_rows = lcl_assignments=>find(
      it_roles = VALUE #( ) it_assignments = lt_assignments iv_as_of = '20260131' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-validity exp = 'ACTIVE' ).
    lt_rows = lcl_assignments=>find(
      it_roles = VALUE #( ) it_assignments = lt_assignments iv_as_of = '20251231' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-validity exp = 'FUTURE' ).
    lt_rows = lcl_assignments=>find(
      it_roles = VALUE #( ) it_assignments = lt_assignments iv_as_of = '20260201' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-validity exp = 'EXPIRED' ).
  ENDMETHOD.

  METHOD invalid_dates.
    cl_abap_unit_assert=>assert_equals( act = lcl_assignments=>valid_date( '20240229' ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = lcl_assignments=>valid_date( '19000229' ) exp = abap_false ).
    cl_abap_unit_assert=>assert_equals( act = lcl_assignments=>valid_date( '20260431' ) exp = abap_false ).
    cl_abap_unit_assert=>assert_equals( act = lcl_assignments=>valid_date( '00000000' ) exp = abap_false ).
    DATA(lt_assignments) = VALUE ty_assignments(
      ( valid_from = '20260201' valid_to = '20260101' ) ).
    DATA(lt_rows) = lcl_assignments=>find(
      it_roles = VALUE #( ) it_assignments = lt_assignments iv_as_of = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-validity exp = 'INVALID' ).
    lt_rows = lcl_assignments=>find(
      it_roles = VALUE #( ) it_assignments = lt_assignments iv_as_of = '00000000' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-validity exp = 'BAD_KEY_DATE' ).
  ENDMETHOD.

  METHOD invalid_endpoints.
    DATA(lt_rows) = lcl_assignments=>find(
      it_roles = VALUE #( )
      it_assignments = VALUE #(
        ( user_name = 'DEMO_USER01' valid_from = '00000000' valid_to = '99991231' )
        ( user_name = 'DEMO_USER02' valid_from = '20260101' valid_to = '20260230' )
        ( user_name = 'DEMO_USER03' valid_from = '20260101' valid_to = '20260101' ) )
      iv_as_of = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-validity exp = 'INVALID' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 2 ]-validity exp = 'INVALID' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 3 ]-validity exp = 'ACTIVE' ).
  ENDMETHOD.

  METHOD empty_assignments.
    cl_abap_unit_assert=>assert_initial( lcl_assignments=>find(
      it_roles = VALUE #( ) it_assignments = VALUE #( )
      iv_as_of = '20260101' iv_role = 'DEMO_READER' ) ).
  ENDMETHOD.

  METHOD missing_role.
    DATA(lt_rows) = lcl_assignments=>find(
      it_roles = VALUE #( ( system_id = 'QAS' client_id = '100' role_name = 'DEMO_READER' )
                          ( system_id = 'DEV' client_id = '200' role_name = 'DEMO_READER' ) )
      it_assignments = VALUE #( ( system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER'
                                  valid_from = '20250101' valid_to = '99991231' ) )
      iv_as_of = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-role_status exp = 'MISSING' ).
  ENDMETHOD.

  METHOD client_zero.
    DATA(lt_rows) = lcl_assignments=>find(
      it_roles = VALUE #( )
      it_assignments = VALUE #( ( system_id = 'DEV' client_id = '000' role_name = 'DEMO_READER' )
                                ( system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER' ) )
      iv_as_of = '20260101' iv_system = 'DEV' iv_client = '000' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-client_id exp = '000' ).
  ENDMETHOD.
ENDCLASS.

* BEGIN OPTIONAL TREE
CLASS lcl_landscape DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES ty_nodes TYPE STANDARD TABLE OF mtreesnode WITH EMPTY KEY.
    CLASS-METHODS build IMPORTING it_roles TYPE ty_roles
                        RETURNING VALUE(rt_nodes) TYPE ty_nodes.
    CLASS-METHODS scope IMPORTING it_roles TYPE ty_roles
                                  iv_node TYPE mtreesnode-node_key
                        RETURNING VALUE(rt_roles) TYPE ty_roles.
ENDCLASS.

CLASS lcl_landscape IMPLEMENTATION.
  METHOD build.
    DATA lt_scopes TYPE SORTED TABLE OF ty_role WITH UNIQUE KEY system_id client_id.
    DATA lv_system TYPE ty_role-system_id.

    APPEND VALUE #( node_key = 'ALL' text = 'All matching roles'
                    isfolder = abap_true ) TO rt_nodes.
    LOOP AT it_roles INTO DATA(ls_role).
      INSERT ls_role INTO TABLE lt_scopes.
    ENDLOOP.

    LOOP AT lt_scopes INTO DATA(ls_scope).
      IF lv_system <> ls_scope-system_id.
        lv_system = ls_scope-system_id.
        APPEND VALUE #( node_key = |S:{ lv_system }| relatkey = 'ALL'
                        relatship = cl_gui_simple_tree=>relat_last_child
                        text = lv_system isfolder = abap_true ) TO rt_nodes.
      ENDIF.
      APPEND VALUE #( node_key = |C:{ lv_system }/{ ls_scope-client_id }|
                      relatkey = |S:{ lv_system }|
                      relatship = cl_gui_simple_tree=>relat_last_child
                      text = ls_scope-client_id ) TO rt_nodes.
    ENDLOOP.
  ENDMETHOD.

  METHOD scope.
    LOOP AT it_roles INTO DATA(ls_role).
      IF iv_node = 'ALL'
        OR iv_node = CONV mtreesnode-node_key( |S:{ ls_role-system_id }| )
        OR iv_node = CONV mtreesnode-node_key( |C:{ ls_role-system_id }/{ ls_role-client_id }| ).
        APPEND ls_role TO rt_roles.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

CLASS lcl_explorer DEFINITION FINAL.
  PUBLIC SECTION.
    METHODS show IMPORTING it_roles TYPE ty_roles
                 RETURNING VALUE(rv_ready) TYPE abap_bool.
    METHODS release_controls.
  PRIVATE SECTION.
    DATA mt_roles TYPE ty_roles.
    DATA mt_visible TYPE ty_roles.
    DATA mo_splitter TYPE REF TO cl_gui_splitter_container.
    DATA mo_tree TYPE REF TO cl_gui_simple_tree.
    DATA mo_alv TYPE REF TO cl_salv_table.
    METHODS on_node FOR EVENT node_double_click OF cl_gui_simple_tree
                    IMPORTING node_key.
ENDCLASS.

CLASS lcl_explorer IMPLEMENTATION.
  METHOD show.
    mt_roles = it_roles.
    mt_visible = it_roles.
    CREATE OBJECT mo_splitter
      EXPORTING parent = cl_gui_container=>screen0 rows = 1 columns = 2
      EXCEPTIONS OTHERS = 1.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    mo_splitter->set_column_width( id = 1 width = 25 ).
    DATA(lo_left) = mo_splitter->get_container( row = 1 column = 1 ).
    DATA(lo_right) = mo_splitter->get_container( row = 1 column = 2 ).
    CREATE OBJECT mo_tree
      EXPORTING parent = lo_left
                node_selection_mode = cl_gui_simple_tree=>node_sel_mode_single
      EXCEPTIONS OTHERS = 1.
    IF sy-subrc <> 0.
      release_controls( ).
      RETURN.
    ENDIF.

    DATA(lt_nodes) = lcl_landscape=>build( mt_roles ).
    mo_tree->add_nodes( EXPORTING table_structure_name = 'MTREESNODE'
                                  node_table = lt_nodes
                        EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      release_controls( ).
      RETURN.
    ENDIF.

    DATA lt_events TYPE cntl_simple_events.
    lt_events = VALUE #( ( eventid = cl_gui_simple_tree=>eventid_node_double_click
                           appl_event = abap_false ) ).
    mo_tree->set_registered_events( EXPORTING events = lt_events EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      release_controls( ).
      RETURN.
    ENDIF.
    SET HANDLER me->on_node FOR mo_tree.
    mo_tree->expand_node( EXPORTING node_key = 'ALL' EXCEPTIONS OTHERS = 1 ).

    TRY.
        cl_salv_table=>factory( EXPORTING r_container = lo_right
                                IMPORTING r_salv_table = mo_alv
                                CHANGING t_table = mt_visible ).
        mo_alv->get_display_settings( )->set_list_header( 'BasisDesk - synthetic demo only' ).
        mo_alv->display( ).
      CATCH cx_salv_msg.
        release_controls( ).
        RETURN.
    ENDTRY.
    cl_gui_cfw=>flush( EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      release_controls( ).
      RETURN.
    ENDIF.
    rv_ready = abap_true.
  ENDMETHOD.

  METHOD on_node.
    mt_visible = lcl_landscape=>scope( it_roles = mt_roles iv_node = node_key ).
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD release_controls.
    IF mo_tree IS BOUND.
      SET HANDLER me->on_node FOR mo_tree ACTIVATION abap_false.
      mo_tree->free( EXCEPTIONS OTHERS = 1 ).
    ENDIF.
    IF mo_splitter IS BOUND.
      mo_splitter->free( EXCEPTIONS OTHERS = 1 ).
    ENDIF.
    cl_gui_cfw=>flush( EXCEPTIONS OTHERS = 1 ).
    CLEAR: mo_tree, mo_splitter, mo_alv.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_landscape DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS deduplicates_clients FOR TESTING.
    METHODS isolates_client_in_system FOR TESTING.
    METHODS keeps_search_scope FOR TESTING.
    METHODS empty_inventory FOR TESTING.
ENDCLASS.

CLASS ltc_landscape IMPLEMENTATION.
  METHOD deduplicates_clients.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_nodes) = lcl_landscape=>build( lo_demo->lif_inventory~list_roles( ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_nodes ) exp = 6 ).
    cl_abap_unit_assert=>assert_equals(
      act = lt_nodes[ node_key = 'C:QAS/100' ]-relatkey exp = 'S:QAS' ).
  ENDMETHOD.

  METHOD isolates_client_in_system.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_roles) = lcl_landscape=>scope(
      it_roles = lo_demo->lif_inventory~list_roles( ) iv_node = 'C:QAS/100' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_roles ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_roles[ 1 ]-system_id exp = 'QAS' ).
  ENDMETHOD.

  METHOD keeps_search_scope.
    DATA(lo_search) = NEW lcl_search( NEW lcl_demo( ) ).
    DATA(lt_filtered) = lo_search->find( iv_role = 'DEMO_TEAM' ).
    cl_abap_unit_assert=>assert_equals(
      act = lcl_landscape=>scope( it_roles = lt_filtered iv_node = 'ALL' )
      exp = lt_filtered ).
    cl_abap_unit_assert=>assert_initial(
      lcl_landscape=>scope( it_roles = lt_filtered iv_node = 'C:QAS/100' ) ).
  ENDMETHOD.

  METHOD empty_inventory.
    DATA lt_empty TYPE ty_roles.
    DATA(lt_nodes) = lcl_landscape=>build( lt_empty ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_nodes ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_nodes[ 1 ]-node_key exp = 'ALL' ).
  ENDMETHOD.
ENDCLASS.

* END OPTIONAL TREE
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
    cl_abap_unit_assert=>assert_equals(
      act = lt_result[ role_name = 'DEMO_REVIEW' ]-status exp = 'RIGHT ONLY' ).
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

CLASS ltc_integration DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS shared_inventory FOR TESTING.
    METHODS composite_assignment_path FOR TESTING.
ENDCLASS.

CLASS ltc_integration IMPLEMENTATION.
  METHOD shared_inventory.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lo_search) = NEW lcl_search( lo_demo ).
    DATA(lt_roles) = lo_demo->lif_inventory~list_roles( ).
    DATA(lt_links) = lo_demo->lif_inventory~list_memberships( ).
    DATA(lt_assignments) = lo_demo->lif_inventory~list_assignments( ).
    DATA(lt_dev) = lo_search->find( iv_system = 'DEV' iv_client = '100' ).
    DATA(lt_qas) = lo_search->find( iv_system = 'QAS' iv_client = '100' ).
    DATA(lt_diff) = lcl_compare=>compare( it_left = lt_dev it_right = lt_qas ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_diff ) exp = 3 ).
    DATA(lt_usage) = lcl_memberships=>find(
      it_roles = lt_roles it_links = lt_links iv_role = 'DEMO_READER'
      iv_reverse = abap_true iv_system = 'QAS' iv_client = '100' ).
    cl_abap_unit_assert=>assert_equals( act = lt_usage[ 1 ]-composite_name exp = 'DEMO_REVIEW' ).
    cl_abap_unit_assert=>assert_equals(
      act = lt_diff[ role_name = lt_usage[ 1 ]-composite_name ]-status exp = 'RIGHT ONLY' ).
    DATA(lt_users) = lcl_assignments=>find(
      it_roles = lt_roles it_assignments = lt_assignments
      iv_role = 'DEMO_READER' iv_system = 'QAS' iv_client = '100' iv_as_of = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_users ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_users[ 1 ]-role_status exp = 'OK' ).
  ENDMETHOD.

  METHOD composite_assignment_path.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_roles) = lo_demo->lif_inventory~list_roles( ).
    DATA(lt_links) = lo_demo->lif_inventory~list_memberships( ).
    DATA(lt_users) = lcl_assignments=>find(
      it_roles = lt_roles it_assignments = lo_demo->lif_inventory~list_assignments( )
      iv_user = 'DEMO_USER02' iv_as_of = '20260101'
      iv_system = 'DEV' iv_client = '100' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_users ) exp = 2 ).
    READ TABLE lt_users INTO DATA(ls_direct) WITH KEY origin = 'DIRECT'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    READ TABLE lt_users INTO DATA(ls_indirect) WITH KEY origin = 'COMPOSITE'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    DATA(lt_members) = lcl_memberships=>find(
      it_roles = lt_roles it_links = lt_links iv_role = ls_direct-role_name
      iv_reverse = abap_false iv_system = ls_direct-system_id iv_client = ls_direct-client_id ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_members ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_members[ 1 ]-member_name exp = ls_indirect-role_name ).
  ENDMETHOD.
ENDCLASS.

CLASS lcl_migration DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_step,
             step_no TYPE i,
             system_id TYPE ty_role-system_id,
             client_id TYPE ty_role-client_id,
             old_role TYPE ty_role-role_name,
             new_role TYPE ty_role-role_name,
             key_date TYPE d,
             action TYPE c LENGTH 24,
             object_name TYPE c LENGTH 30,
             valid_from TYPE d,
             valid_to TYPE d,
             status TYPE c LENGTH 12,
             note TYPE c LENGTH 120,
           END OF ty_step,
           ty_steps TYPE STANDARD TABLE OF ty_step WITH EMPTY KEY.
    CLASS-METHODS preview IMPORTING it_roles TYPE ty_roles
                                    it_links TYPE ty_memberships
                                    it_assignments TYPE ty_assignments
                                    iv_system TYPE ty_role-system_id
                                    iv_client TYPE ty_role-client_id
                                    iv_old TYPE ty_role-role_name
                                    iv_new TYPE ty_role-role_name
                                    iv_date TYPE d
                          RETURNING VALUE(rt_steps) TYPE ty_steps.
ENDCLASS.

CLASS lcl_migration IMPLEMENTATION.
  METHOD preview.
    DATA lv_source_count TYPE i.
    DATA lv_source_kind TYPE ty_role-role_kind.
    DATA lv_target_count TYPE i.
    LOOP AT it_roles INTO DATA(ls_role)
      WHERE system_id = iv_system AND client_id = iv_client.
      IF ls_role-role_name = iv_old.
        lv_source_count = lv_source_count + 1.
        lv_source_kind = ls_role-role_kind.
      ENDIF.
      IF ls_role-role_name = iv_new.
        lv_target_count = lv_target_count + 1.
      ENDIF.
    ENDLOOP.

    IF iv_system IS INITIAL OR iv_old IS INITIAL OR iv_new IS INITIAL
       OR iv_old = iv_new OR lcl_assignments=>valid_date( iv_date ) = abap_false.
      APPEND VALUE #( action = 'CHECK_INPUT' status = 'BLOCKED'
        note = 'Specify a system, distinct role names and a valid key date.' ) TO rt_steps.
    ENDIF.
    IF lv_source_count <> 1 OR lv_source_kind <> 'SINGLE'.
      APPEND VALUE #( action = 'CHECK_SOURCE' object_name = iv_old status = 'BLOCKED'
        note = 'Exactly one existing single source role is required in this scope.' ) TO rt_steps.
    ENDIF.
    IF lv_target_count > 0.
      APPEND VALUE #( action = 'CHECK_TARGET' object_name = iv_new status = 'BLOCKED'
        note = 'Target role already exists in this scope; do not overwrite.' ) TO rt_steps.
    ENDIF.

    LOOP AT it_links INTO DATA(ls_link)
      WHERE system_id = iv_system AND client_id = iv_client.
      IF ls_link-composite_name = iv_old OR ls_link-composite_name = iv_new
         OR ls_link-member_name = iv_new.
        APPEND VALUE #( action = 'CHECK_MEMBERSHIP' object_name = ls_link-composite_name
          status = 'BLOCKED' note = 'Unexpected source parent or existing target reference.' ) TO rt_steps.
      ELSEIF ls_link-member_name = iv_old.
        DATA lv_parent_count TYPE i.
        DATA lv_parent_kind TYPE ty_role-role_kind.
        CLEAR: lv_parent_count, lv_parent_kind.
        LOOP AT it_roles INTO ls_role
          WHERE system_id = iv_system AND client_id = iv_client
            AND role_name = ls_link-composite_name.
          lv_parent_count = lv_parent_count + 1.
          lv_parent_kind = ls_role-role_kind.
        ENDLOOP.
        IF lv_parent_count <> 1 OR lv_parent_kind <> 'COMPOSITE'.
          APPEND VALUE #( action = 'CHECK_MEMBERSHIP' object_name = ls_link-composite_name
            status = 'BLOCKED' note = 'Missing or ambiguous composite parent in this scope.' ) TO rt_steps.
        ENDIF.
      ENDIF.
    ENDLOOP.

    LOOP AT it_assignments INTO DATA(ls_assign)
      WHERE system_id = iv_system AND client_id = iv_client.
      IF ls_assign-role_name = iv_new.
        APPEND VALUE #( action = 'CHECK_ASSIGNMENT' object_name = ls_assign-user_name
          status = 'BLOCKED' note = 'Existing target assignment reference; investigate.' ) TO rt_steps.
      ELSEIF ls_assign-role_name = iv_old.
        IF ls_assign-user_name IS INITIAL
           OR lcl_assignments=>valid_date( ls_assign-valid_from ) = abap_false
           OR lcl_assignments=>valid_date( ls_assign-valid_to ) = abap_false
           OR ls_assign-valid_from > ls_assign-valid_to
           OR ( ls_assign-origin <> 'DIRECT' AND ls_assign-origin <> 'COMPOSITE' ).
          APPEND VALUE #( action = 'CHECK_ASSIGNMENT' object_name = ls_assign-user_name
            valid_from = ls_assign-valid_from valid_to = ls_assign-valid_to
            status = 'BLOCKED' note = 'Invalid user, dates or assignment origin; investigate.' ) TO rt_steps.
        ENDIF.
      ENDIF.
    ENDLOOP.

    IF rt_steps IS INITIAL.
      APPEND VALUE #( action = 'COPY_ROLE' object_name = iv_new status = 'PREVIEW'
        note = 'Proposed copy only; compare authorization content and organizational levels.' ) TO rt_steps.
      APPEND VALUE #( action = 'GENERATE_PROFILE' object_name = iv_new status = 'MANUAL_GATE'
        note = 'Verify generated profile and role maintenance status in approved SAP process.' ) TO rt_steps.
      LOOP AT it_links INTO ls_link
        WHERE system_id = iv_system AND client_id = iv_client AND member_name = iv_old.
        APPEND VALUE #( action = 'ADD_MEMBERSHIP' object_name = ls_link-composite_name
          status = 'PREVIEW' note = 'Add new role without removing old role.' ) TO rt_steps.
      ENDLOOP.
      LOOP AT it_assignments INTO ls_assign
        WHERE system_id = iv_system AND client_id = iv_client AND role_name = iv_old.
        DATA ls_step TYPE ty_step.
        CLEAR ls_step.
        ls_step-object_name = ls_assign-user_name.
        ls_step-valid_from = ls_assign-valid_from.
        ls_step-valid_to = ls_assign-valid_to.
        IF ls_assign-origin = 'COMPOSITE'.
          ls_step-action = 'REVIEW_INHERITED'.
          ls_step-status = 'REVIEW'.
          ls_step-note = 'Verify actual parent and user comparison; never copy as direct assignment.'.
        ELSEIF ls_assign-valid_to < iv_date.
          ls_step-action = 'REVIEW_HISTORY'.
          ls_step-status = 'REVIEW'.
          ls_step-note = 'Expired direct assignment: retain historical evidence; do not reactivate.'.
        ELSE.
          ls_step-action = 'ADD_DIRECT'.
          ls_step-status = 'PREVIEW'.
          ls_step-note = 'Preserve original validity interval; verify target and local approval.'.
        ENDIF.
        APPEND ls_step TO rt_steps.
      ENDLOOP.
      APPEND VALUE #( action = 'VERIFY_NEW' status = 'MANUAL_GATE'
        note = 'Reconcile scope, membership, direct and inherited access; verify user comparison.' ) TO rt_steps.
      APPEND VALUE #( action = 'CTS_CREATE_VERIFY' status = 'MANUAL_GATE'
        note = 'Confirm approved creation transport and target checks where applicable.' ) TO rt_steps.
      APPEND VALUE #( action = 'CTS_DELETE_PREPARE' status = 'MANUAL_GATE'
        note = 'Capture old role on approved deletion transport BEFORE deleting; verify applicability.' ) TO rt_steps.
      APPEND VALUE #( action = 'RETIRE_OLD_LINKS' object_name = iv_old status = 'MANUAL_GATE'
        note = 'Only after replacement verified; reconcile old links, validity and approved transport sequence.' ) TO rt_steps.
      APPEND VALUE #( action = 'DELETE_OLD_ROLE' object_name = iv_old status = 'MANUAL_GATE'
        note = 'Requires explicit approval, dependency recheck and prepared deletion transport.' ) TO rt_steps.
      APPEND VALUE #( action = 'CTS_DELETE_VERIFY' status = 'MANUAL_GATE'
        note = 'Approved release/import and final target checks; no automatic transport execution.' ) TO rt_steps.
    ENDIF.

    DATA lv_index TYPE i.
    LOOP AT rt_steps ASSIGNING FIELD-SYMBOL(<ls_step>).
      lv_index = lv_index + 1.
      <ls_step>-step_no = lv_index.
      <ls_step>-system_id = iv_system.
      <ls_step>-client_id = iv_client.
      <ls_step>-old_role = iv_old.
      <ls_step>-new_role = iv_new.
      <ls_step>-key_date = iv_date.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_migration DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS scoped_plan FOR TESTING.
    METHODS deterministic FOR TESTING.
    METHODS target_collision FOR TESTING.
    METHODS source_missing FOR TESTING.
    METHODS same_role FOR TESTING.
    METHODS expired_history FOR TESTING.
    METHODS invalid_reference FOR TESTING.
    METHODS dangling_target FOR TESTING.
    METHODS delete_gate_order FOR TESTING.
    METHODS future_assignment FOR TESTING.
    METHODS other_scope_target FOR TESTING.
    METHODS ambiguous_parent FOR TESTING.
ENDCLASS.

CLASS ltc_migration IMPLEMENTATION.
  METHOD scoped_plan.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_steps) = lcl_migration=>preview(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = lo_demo->lif_inventory~list_memberships( )
      it_assignments = lo_demo->lif_inventory~list_assignments( )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_steps ) exp = 11 ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'ADD_MEMBERSHIP' ]-object_name exp = 'DEMO_TEAM' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'ADD_DIRECT' ]-object_name exp = 'DEMO_USER01' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'ADD_DIRECT' ]-valid_from exp = '20250101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'REVIEW_INHERITED' ]-object_name exp = 'DEMO_USER02' ).
    LOOP AT lt_steps INTO DATA(ls_step).
      cl_abap_unit_assert=>assert_equals( act = ls_step-system_id exp = 'DEV' ).
      cl_abap_unit_assert=>assert_equals( act = ls_step-client_id exp = '100' ).
    ENDLOOP.
  ENDMETHOD.

  METHOD deterministic.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_roles) = lo_demo->lif_inventory~list_roles( ).
    DATA(lt_links) = lo_demo->lif_inventory~list_memberships( ).
    DATA(lt_assign) = lo_demo->lif_inventory~list_assignments( ).
    DATA(lt_first) = lcl_migration=>preview(
      it_roles = lt_roles it_links = lt_links it_assignments = lt_assign
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    DATA(lt_second) = lcl_migration=>preview(
      it_roles = lt_roles it_links = lt_links it_assignments = lt_assign
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_first exp = lt_second ).
    cl_abap_unit_assert=>assert_equals( act = lt_roles exp = lo_demo->lif_inventory~list_roles( ) ).
    cl_abap_unit_assert=>assert_equals( act = lt_links exp = lo_demo->lif_inventory~list_memberships( ) ).
    cl_abap_unit_assert=>assert_equals( act = lt_assign exp = lo_demo->lif_inventory~list_assignments( ) ).
  ENDMETHOD.

  METHOD target_collision.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_steps) = lcl_migration=>preview(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = lo_demo->lif_inventory~list_memberships( )
      it_assignments = lo_demo->lif_inventory~list_assignments( )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_TEAM' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'CHECK_TARGET' ]-status exp = 'BLOCKED' ).
    LOOP AT lt_steps INTO DATA(ls_step).
      cl_abap_unit_assert=>assert_equals( act = ls_step-status exp = 'BLOCKED' ).
    ENDLOOP.
  ENDMETHOD.

  METHOD source_missing.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_steps) = lcl_migration=>preview(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = VALUE #( ) it_assignments = VALUE #( )
      iv_system = 'QAS' iv_client = '100' iv_old = 'DEMO_TEAM'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_steps ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-action exp = 'CHECK_SOURCE' ).
  ENDMETHOD.

  METHOD same_role.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_steps) = lcl_migration=>preview(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = VALUE #( ) it_assignments = VALUE #( )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_READER' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'CHECK_INPUT' ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD expired_history.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_steps) = lcl_migration=>preview(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = lo_demo->lif_inventory~list_memberships( )
      it_assignments = lo_demo->lif_inventory~list_assignments( )
      iv_system = 'DEV' iv_client = '200' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'REVIEW_HISTORY' ]-valid_to exp = '20241231' ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY action = 'ADD_DIRECT'.
    cl_abap_unit_assert=>assert_equals( act = sy-subrc exp = 4 ).
  ENDMETHOD.

  METHOD invalid_reference.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_steps) = lcl_migration=>preview(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = VALUE #( ( system_id = 'DEV' client_id = '100'
                            composite_name = 'DEMO_REVIEW' member_name = 'DEMO_READER' ) )
      it_assignments = VALUE #( ( system_id = 'DEV' client_id = '100' user_name = 'DEMO_USER01'
        role_name = 'DEMO_READER' valid_from = '20260201' valid_to = '20260101' origin = 'DIRECT' ) )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_steps ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'CHECK_MEMBERSHIP' ]-status exp = 'BLOCKED' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'CHECK_ASSIGNMENT' ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD dangling_target.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_steps) = lcl_migration=>preview(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = VALUE #( ( system_id = 'DEV' client_id = '100'
                            composite_name = 'DEMO_TEAM' member_name = 'DEMO_NEW' ) )
      it_assignments = VALUE #( )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_steps ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD future_assignment.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_steps) = lcl_migration=>preview(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = VALUE #( )
      it_assignments = VALUE #( ( system_id = 'DEV' client_id = '100' user_name = 'DEMO_USER01'
        role_name = 'DEMO_READER' valid_from = '20270101' valid_to = '20271231' origin = 'DIRECT' ) )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'ADD_DIRECT' ]-valid_from exp = '20270101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'ADD_DIRECT' ]-valid_to exp = '20271231' ).
  ENDMETHOD.

  METHOD other_scope_target.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_steps) = lcl_migration=>preview(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = lo_demo->lif_inventory~list_memberships( )
      it_assignments = lo_demo->lif_inventory~list_assignments( )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_REVIEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-action exp = 'COPY_ROLE' ).
  ENDMETHOD.

  METHOD ambiguous_parent.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_roles) = lo_demo->lif_inventory~list_roles( ).
    APPEND VALUE #( system_id = 'DEV' client_id = '100'
      role_name = 'DEMO_TEAM' role_kind = 'SINGLE' ) TO lt_roles.
    DATA(lt_steps) = lcl_migration=>preview(
      it_roles = lt_roles it_links = lo_demo->lif_inventory~list_memberships( )
      it_assignments = lo_demo->lif_inventory~list_assignments( )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_steps ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-action exp = 'CHECK_MEMBERSHIP' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD delete_gate_order.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_steps) = lcl_migration=>preview(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = lo_demo->lif_inventory~list_memberships( )
      it_assignments = lo_demo->lif_inventory~list_assignments( )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    DATA(ls_prepare) = lt_steps[ action = 'CTS_DELETE_PREPARE' ].
    DATA(ls_delete) = lt_steps[ action = 'DELETE_OLD_ROLE' ].
    DATA(ls_verify) = lt_steps[ action = 'VERIFY_NEW' ].
    cl_abap_unit_assert=>assert_equals( act = xsdbool( ls_verify-step_no < ls_prepare-step_no ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = xsdbool( ls_prepare-step_no < ls_delete-step_no ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = ls_delete-status exp = 'MANUAL_GATE' ).
  ENDMETHOD.
ENDCLASS.

CLASS lcl_demo_audit DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES ty_actor TYPE c LENGTH 12.
    TYPES ty_reason TYPE c LENGTH 80.
    TYPES ty_state TYPE c LENGTH 16.
    TYPES: BEGIN OF ty_event,
             preview_id TYPE c LENGTH 12,
             seq_no TYPE i,
             event_time TYPE timestamp,
             system_id TYPE ty_role-system_id,
             client_id TYPE ty_role-client_id,
             old_role TYPE ty_role-role_name,
             new_role TYPE ty_role-role_name,
             key_date TYPE d,
             actor TYPE ty_actor,
             event_kind TYPE c LENGTH 16,
             state TYPE ty_state,
             reason TYPE ty_reason,
             detail TYPE c LENGTH 100,
           END OF ty_event,
           ty_events TYPE STANDARD TABLE OF ty_event WITH EMPTY KEY.
    CONSTANTS c_author TYPE ty_actor VALUE 'DEMO_AUTHOR'.
    CONSTANTS c_reviewer TYPE ty_actor VALUE 'DEMO_REVIEW'.
    METHODS constructor IMPORTING it_preview TYPE lcl_migration=>ty_steps.
    METHODS decide IMPORTING it_current TYPE lcl_migration=>ty_steps
                             iv_actor TYPE ty_actor
                             iv_decision TYPE c
                             iv_reason TYPE ty_reason
                   RETURNING VALUE(rv_accepted) TYPE abap_bool.
    METHODS history RETURNING VALUE(rt_events) TYPE ty_events.
    METHODS state RETURNING VALUE(rv_state) TYPE ty_state.
  PRIVATE SECTION.
    DATA mt_snapshot TYPE lcl_migration=>ty_steps.
    DATA mt_events TYPE ty_events.
    DATA mv_state TYPE ty_state.
    METHODS record IMPORTING iv_actor TYPE ty_actor
                             iv_kind TYPE ty_event-event_kind
                             iv_reason TYPE ty_reason OPTIONAL
                             iv_detail TYPE ty_event-detail OPTIONAL.
ENDCLASS.

CLASS lcl_demo_audit IMPLEMENTATION.
  METHOD constructor.
    mt_snapshot = it_preview.
    mv_state = 'OPEN'.
    READ TABLE mt_snapshot INDEX 1 INTO DATA(ls_first).
    IF sy-subrc <> 0 OR ls_first-system_id IS INITIAL
       OR ls_first-old_role IS INITIAL OR ls_first-new_role IS INITIAL
       OR ls_first-old_role = ls_first-new_role
       OR lcl_assignments=>valid_date( ls_first-key_date ) = abap_false.
      mv_state = 'BLOCKED'.
    ENDIF.
    DATA lv_seq TYPE i.
    LOOP AT mt_snapshot INTO DATA(ls_step).
      lv_seq = lv_seq + 1.
      IF ls_step-step_no <> lv_seq
         OR ls_step-system_id <> ls_first-system_id
         OR ls_step-client_id <> ls_first-client_id
         OR ls_step-old_role <> ls_first-old_role
         OR ls_step-new_role <> ls_first-new_role
         OR ls_step-key_date <> ls_first-key_date
         OR ( ls_step-status <> 'PREVIEW' AND ls_step-status <> 'REVIEW'
              AND ls_step-status <> 'MANUAL_GATE' ).
        mv_state = 'BLOCKED'.
      ENDIF.
    ENDLOOP.
    record( iv_actor = c_author iv_kind = 'SUBMITTED'
            iv_detail = 'Synthetic preview snapshot; no actual change request.' ).
  ENDMETHOD.

  METHOD decide.
    rv_accepted = abap_false.
    IF mv_state <> 'OPEN'.
      record( iv_actor = iv_actor iv_kind = 'REFUSED' iv_reason = iv_reason
              iv_detail = 'Preview is blocked, stale or already decided.' ).
      RETURN.
    ENDIF.
    IF iv_actor <> c_reviewer.
      record( iv_actor = iv_actor iv_kind = 'REFUSED' iv_reason = iv_reason
              iv_detail = 'Only the distinct simulated reviewer may decide.' ).
      RETURN.
    ENDIF.
    IF ( iv_decision <> 'A' AND iv_decision <> 'R' ) OR iv_reason IS INITIAL.
      record( iv_actor = iv_actor iv_kind = 'REFUSED' iv_reason = iv_reason
              iv_detail = 'A or R and a non-empty reason are required.' ).
      RETURN.
    ENDIF.
    IF it_current <> mt_snapshot.
      mv_state = 'STALE'.
      record( iv_actor = iv_actor iv_kind = 'REFUSED' iv_reason = iv_reason
              iv_detail = 'Current preview differs; regenerate and review a new snapshot.' ).
      RETURN.
    ENDIF.
    IF iv_decision = 'A'.
      mv_state = 'DEMO_APPROVED'.
      record( iv_actor = iv_actor iv_kind = 'DEMO_APPROVAL' iv_reason = iv_reason
              iv_detail = 'Preview only. Manual gates, authorizations and actual approvals remain open.' ).
    ELSE.
      mv_state = 'DEMO_REJECTED'.
      record( iv_actor = iv_actor iv_kind = 'DEMO_REJECTION' iv_reason = iv_reason
              iv_detail = 'Preview rejected; no execution path exists.' ).
    ENDIF.
    rv_accepted = abap_true.
  ENDMETHOD.

  METHOD record.
    DATA ls_event TYPE ty_event.
    ls_event-preview_id = 'DEMO-1'.
    ls_event-seq_no = lines( mt_events ) + 1.
    GET TIME STAMP FIELD ls_event-event_time.
    READ TABLE mt_snapshot INDEX 1 INTO DATA(ls_first).
    IF sy-subrc = 0.
      ls_event-system_id = ls_first-system_id.
      ls_event-client_id = ls_first-client_id.
      ls_event-old_role = ls_first-old_role.
      ls_event-new_role = ls_first-new_role.
      ls_event-key_date = ls_first-key_date.
    ENDIF.
    ls_event-actor = iv_actor.
    ls_event-event_kind = iv_kind.
    ls_event-state = mv_state.
    ls_event-reason = iv_reason.
    ls_event-detail = iv_detail.
    APPEND ls_event TO mt_events.
  ENDMETHOD.

  METHOD history.
    rt_events = mt_events.
  ENDMETHOD.

  METHOD state.
    rv_state = mv_state.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_demo_audit DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mt_plan TYPE lcl_migration=>ty_steps.
    METHODS setup.
    METHODS approval FOR TESTING.
    METHODS rejection FOR TESTING.
    METHODS self_approval FOR TESTING.
    METHODS blocked_plan FOR TESTING.
    METHODS stale_plan FOR TESTING.
    METHODS repeat_decision FOR TESTING.
    METHODS missing_reason FOR TESTING.
    METHODS scope_mismatch FOR TESTING.
    METHODS immutable_snapshot FOR TESTING.
    METHODS unknown_actor FOR TESTING.
    METHODS unknown_status FOR TESTING.
    METHODS empty_preview FOR TESTING.
    METHODS invalid_decision FOR TESTING.
ENDCLASS.

CLASS ltc_demo_audit IMPLEMENTATION.
  METHOD setup.
    DATA(lo_demo) = NEW lcl_demo( ).
    mt_plan = lcl_migration=>preview(
      it_roles = lo_demo->lif_inventory~list_roles( )
      it_links = lo_demo->lif_inventory~list_memberships( )
      it_assignments = lo_demo->lif_inventory~list_assignments( )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
  ENDMETHOD.

  METHOD approval.
    DATA(lo_audit) = NEW lcl_demo_audit( mt_plan ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'OPEN' ).
    DATA(lv_ok) = lo_audit->decide( it_current = mt_plan
      iv_actor = lcl_demo_audit=>c_reviewer iv_decision = 'A' iv_reason = 'Demo review' ).
    cl_abap_unit_assert=>assert_equals( act = lv_ok exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'DEMO_APPROVED' ).
    DATA(lt_events) = lo_audit->history( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_events ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_events[ 1 ]-actor exp = lcl_demo_audit=>c_author ).
    cl_abap_unit_assert=>assert_equals( act = lt_events[ 2 ]-seq_no exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_events[ 2 ]-reason exp = 'Demo review' ).
    cl_abap_unit_assert=>assert_equals( act = lt_events[ 2 ]-system_id exp = 'DEV' ).
    cl_abap_unit_assert=>assert_equals( act = lt_events[ 2 ]-client_id exp = '100' ).
    cl_abap_unit_assert=>assert_not_initial( lt_events[ 2 ]-event_time ).
  ENDMETHOD.

  METHOD rejection.
    DATA(lo_audit) = NEW lcl_demo_audit( mt_plan ).
    DATA(lv_ok) = lo_audit->decide( it_current = mt_plan
      iv_actor = lcl_demo_audit=>c_reviewer iv_decision = 'R' iv_reason = 'Demo rejection' ).
    cl_abap_unit_assert=>assert_equals( act = lv_ok exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'DEMO_REJECTED' ).
  ENDMETHOD.

  METHOD self_approval.
    DATA(lo_audit) = NEW lcl_demo_audit( mt_plan ).
    DATA(lv_ok) = lo_audit->decide( it_current = mt_plan
      iv_actor = lcl_demo_audit=>c_author iv_decision = 'A' iv_reason = 'Self review' ).
    cl_abap_unit_assert=>assert_initial( lv_ok ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'OPEN' ).
    DATA(lt_events) = lo_audit->history( ).
    cl_abap_unit_assert=>assert_equals( act = lt_events[ 2 ]-event_kind exp = 'REFUSED' ).
  ENDMETHOD.

  METHOD blocked_plan.
    mt_plan[ 1 ]-status = 'BLOCKED'.
    DATA(lo_audit) = NEW lcl_demo_audit( mt_plan ).
    DATA(lv_ok) = lo_audit->decide( it_current = mt_plan
      iv_actor = lcl_demo_audit=>c_reviewer iv_decision = 'A' iv_reason = 'Blocked demo' ).
    cl_abap_unit_assert=>assert_initial( lv_ok ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD stale_plan.
    DATA(lo_audit) = NEW lcl_demo_audit( mt_plan ).
    DATA(lt_changed) = mt_plan.
    lt_changed[ 1 ]-note = 'Changed preview'.
    DATA(lv_ok) = lo_audit->decide( it_current = lt_changed
      iv_actor = lcl_demo_audit=>c_reviewer iv_decision = 'A' iv_reason = 'Changed data' ).
    cl_abap_unit_assert=>assert_initial( lv_ok ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'STALE' ).
  ENDMETHOD.

  METHOD repeat_decision.
    DATA(lo_audit) = NEW lcl_demo_audit( mt_plan ).
    DATA(lv_ok) = lo_audit->decide( it_current = mt_plan
      iv_actor = lcl_demo_audit=>c_reviewer iv_decision = 'A' iv_reason = 'First decision' ).
    cl_abap_unit_assert=>assert_equals( act = lv_ok exp = abap_true ).
    lv_ok = lo_audit->decide( it_current = mt_plan
      iv_actor = lcl_demo_audit=>c_reviewer iv_decision = 'R' iv_reason = 'Second decision' ).
    cl_abap_unit_assert=>assert_initial( lv_ok ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'DEMO_APPROVED' ).
    DATA(lt_events) = lo_audit->history( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_events ) exp = 3 ).
  ENDMETHOD.

  METHOD missing_reason.
    DATA(lo_audit) = NEW lcl_demo_audit( mt_plan ).
    DATA(lv_ok) = lo_audit->decide( it_current = mt_plan
      iv_actor = lcl_demo_audit=>c_reviewer iv_decision = 'A' iv_reason = space ).
    cl_abap_unit_assert=>assert_initial( lv_ok ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'OPEN' ).
  ENDMETHOD.

  METHOD scope_mismatch.
    mt_plan[ 2 ]-client_id = '200'.
    DATA(lo_audit) = NEW lcl_demo_audit( mt_plan ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD unknown_actor.
    DATA(lo_audit) = NEW lcl_demo_audit( mt_plan ).
    DATA(lv_ok) = lo_audit->decide( it_current = mt_plan
      iv_actor = 'OTHER' iv_decision = 'A' iv_reason = 'Unknown actor' ).
    cl_abap_unit_assert=>assert_initial( lv_ok ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'OPEN' ).
  ENDMETHOD.

  METHOD unknown_status.
    mt_plan[ 1 ]-status = 'UNEXPECTED'.
    DATA(lo_audit) = NEW lcl_demo_audit( mt_plan ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD empty_preview.
    DATA(lo_audit) = NEW lcl_demo_audit( VALUE #( ) ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'BLOCKED' ).
    DATA(lt_events) = lo_audit->history( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_events ) exp = 1 ).
  ENDMETHOD.

  METHOD invalid_decision.
    DATA(lo_audit) = NEW lcl_demo_audit( mt_plan ).
    DATA(lv_ok) = lo_audit->decide( it_current = mt_plan
      iv_actor = lcl_demo_audit=>c_reviewer iv_decision = 'X' iv_reason = 'Invalid choice' ).
    cl_abap_unit_assert=>assert_initial( lv_ok ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'OPEN' ).
  ENDMETHOD.

  METHOD immutable_snapshot.
    DATA(lo_audit) = NEW lcl_demo_audit( mt_plan ).
    DATA(lt_original) = mt_plan.
    mt_plan[ 1 ]-note = 'Caller changed data'.
    DATA(lt_events) = lo_audit->history( ).
    CLEAR lt_events.
    DATA(lv_ok) = lo_audit->decide( it_current = lt_original
      iv_actor = lcl_demo_audit=>c_reviewer iv_decision = 'A' iv_reason = 'Original snapshot' ).
    cl_abap_unit_assert=>assert_equals( act = lv_ok exp = abap_true ).
    lt_events = lo_audit->history( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_events ) exp = 2 ).
  ENDMETHOD.
ENDCLASS.

CLASS lcl_batch_migration DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES ty_scope_key TYPE c LENGTH 7.
    TYPES ty_selection TYPE RANGE OF ty_scope_key.
    TYPES ty_scopes TYPE SORTED TABLE OF ty_scope_key WITH UNIQUE KEY table_line.
    CLASS-METHODS validate_selection
      IMPORTING it_selection TYPE ty_selection
      EXPORTING et_scopes TYPE ty_scopes ev_error TYPE string.
    CLASS-METHODS preview
      IMPORTING it_roles TYPE ty_roles
                it_links TYPE ty_memberships
                it_assignments TYPE ty_assignments
                it_scopes TYPE ty_scopes
                iv_old TYPE ty_role-role_name
                iv_new TYPE ty_role-role_name
                iv_date TYPE d
      RETURNING VALUE(rt_steps) TYPE lcl_migration=>ty_steps.
  PRIVATE SECTION.
    CLASS-METHODS valid_scope
      IMPORTING iv_scope TYPE ty_scope_key
      RETURNING VALUE(rv_valid) TYPE abap_bool.
ENDCLASS.

CLASS lcl_batch_migration IMPLEMENTATION.
  METHOD valid_scope.
    rv_valid = abap_false.
    IF strlen( iv_scope ) <> 7 OR iv_scope+3(1) <> '/'
       OR iv_scope(1) CN 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
       OR iv_scope+1(2) CN 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
       OR iv_scope+4(3) CN '0123456789'.
      RETURN.
    ENDIF.
    rv_valid = abap_true.
  ENDMETHOD.

  METHOD validate_selection.
    CLEAR: et_scopes, ev_error.
    IF it_selection IS INITIAL.
      ev_error = 'Select at least one exact SID/client pair.'.
      RETURN.
    ENDIF.
    LOOP AT it_selection INTO DATA(ls_selection).
      IF ls_selection-sign <> 'I' OR ls_selection-option <> 'EQ'
         OR ls_selection-high IS NOT INITIAL
         OR valid_scope( ls_selection-low ) = abap_false.
        CLEAR et_scopes.
        ev_error = 'Use exact included SID/NNN pairs only; no patterns or ranges.'.
        RETURN.
      ENDIF.
      INSERT ls_selection-low INTO TABLE et_scopes.
    ENDLOOP.
  ENDMETHOD.

  METHOD preview.
    IF it_scopes IS INITIAL.
      APPEND VALUE #( step_no = 1 old_role = iv_old new_role = iv_new key_date = iv_date
        action = 'CHECK_SCOPE' status = 'BLOCKED' note = 'No explicit scopes selected.' ) TO rt_steps.
      RETURN.
    ENDIF.
    DATA lt_diagnostics TYPE lcl_migration=>ty_steps.
    DATA lt_held TYPE lcl_migration=>ty_steps.
    DATA lv_blocked TYPE abap_bool.
    LOOP AT it_scopes INTO DATA(lv_scope).
      DATA lv_system TYPE ty_role-system_id.
      DATA lv_client TYPE ty_role-client_id.
      CLEAR: lv_system, lv_client.
      IF valid_scope( lv_scope ) = abap_false.
        lv_blocked = abap_true.
        APPEND VALUE #( old_role = iv_old new_role = iv_new key_date = iv_date
          object_name = lv_scope action = 'CHECK_SCOPE' status = 'BLOCKED'
          note = 'Malformed scope; no proposal generated.' ) TO lt_diagnostics.
        CONTINUE.
      ENDIF.
      lv_system = lv_scope(3).
      lv_client = lv_scope+4(3).
      DATA(lt_scope_steps) = lcl_migration=>preview(
        it_roles = it_roles it_links = it_links it_assignments = it_assignments
        iv_system = lv_system iv_client = lv_client
        iv_old = iv_old iv_new = iv_new iv_date = iv_date ).
      DATA lv_scope_blocked TYPE abap_bool.
      CLEAR lv_scope_blocked.
      LOOP AT lt_scope_steps INTO DATA(ls_scope_step).
        IF ls_scope_step-status <> 'PREVIEW' AND ls_scope_step-status <> 'REVIEW'
           AND ls_scope_step-status <> 'MANUAL_GATE'.
          lv_scope_blocked = abap_true.
        ENDIF.
      ENDLOOP.
      IF lv_scope_blocked = abap_true OR lt_scope_steps IS INITIAL.
        lv_blocked = abap_true.
        IF lt_scope_steps IS INITIAL.
          APPEND VALUE #( system_id = lv_system client_id = lv_client old_role = iv_old
            new_role = iv_new key_date = iv_date action = 'CHECK_SCOPE' status = 'BLOCKED'
            note = 'No scoped preview produced; investigate.' ) TO lt_diagnostics.
        ELSE.
          LOOP AT lt_scope_steps INTO DATA(ls_step).
            IF ls_step-status = 'BLOCKED'.
              APPEND ls_step TO lt_diagnostics.
            ELSEIF ls_step-status <> 'PREVIEW' AND ls_step-status <> 'REVIEW'
                   AND ls_step-status <> 'MANUAL_GATE'.
              APPEND VALUE #( system_id = lv_system client_id = lv_client old_role = iv_old
                new_role = iv_new key_date = iv_date action = 'CHECK_SCOPE' status = 'BLOCKED'
                note = 'Unexpected scoped planner status; investigate.' ) TO lt_diagnostics.
            ENDIF.
          ENDLOOP.
        ENDIF.
      ELSE.
        APPEND LINES OF lt_scope_steps TO rt_steps.
        APPEND VALUE #( system_id = lv_system client_id = lv_client old_role = iv_old
          new_role = iv_new key_date = iv_date action = 'CHECK_SCOPE' status = 'HELD'
          note = 'Another selected scope is blocked; no proposed changes shown.' ) TO lt_held.
      ENDIF.
    ENDLOOP.
    IF lv_blocked = abap_true.
      rt_steps = lt_diagnostics.
      APPEND LINES OF lt_held TO rt_steps.
      SORT rt_steps STABLE BY system_id client_id object_name action.
    ENDIF.
    DATA lv_index TYPE i.
    LOOP AT rt_steps ASSIGNING FIELD-SYMBOL(<ls_step>).
      lv_index = lv_index + 1.
      <ls_step>-step_no = lv_index.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_batch_migration DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mt_roles TYPE ty_roles.
    DATA mt_links TYPE ty_memberships.
    DATA mt_assign TYPE ty_assignments.
    METHODS setup.
    METHODS exact_selection FOR TESTING.
    METHODS invalid_selection FOR TESTING.
    METHODS empty_selection FOR TESTING.
    METHODS all_scopes FOR TESTING.
    METHODS collision_holds_all FOR TESTING.
    METHODS missing_source FOR TESTING.
    METHODS unknown_scope FOR TESTING.
    METHODS stable_order FOR TESTING.
    METHODS explicit_client_zero FOR TESTING.
    METHODS malformed_core_scope FOR TESTING.
    METHODS all_scopes_blocked FOR TESTING.
    METHODS invalid_dependency_holds FOR TESTING.
ENDCLASS.

CLASS ltc_batch_migration IMPLEMENTATION.
  METHOD setup.
    DATA(lo_demo) = NEW lcl_demo( ).
    mt_roles = lo_demo->lif_inventory~list_roles( ).
    mt_links = lo_demo->lif_inventory~list_memberships( ).
    mt_assign = lo_demo->lif_inventory~list_assignments( ).
  ENDMETHOD.

  METHOD exact_selection.
    DATA lt_scopes TYPE lcl_batch_migration=>ty_scopes.
    DATA lv_error TYPE string.
    lcl_batch_migration=>validate_selection(
      EXPORTING it_selection = VALUE #( ( sign = 'I' option = 'EQ' low = 'QAS/100' )
                                        ( sign = 'I' option = 'EQ' low = 'DEV/100' )
                                        ( sign = 'I' option = 'EQ' low = 'DEV/100' ) )
      IMPORTING et_scopes = lt_scopes ev_error = lv_error ).
    cl_abap_unit_assert=>assert_initial( lv_error ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_scopes ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_scopes[ 1 ] exp = 'DEV/100' ).
    cl_abap_unit_assert=>assert_equals( act = lt_scopes[ 2 ] exp = 'QAS/100' ).
  ENDMETHOD.

  METHOD invalid_selection.
    DATA lt_scopes TYPE lcl_batch_migration=>ty_scopes.
    DATA lv_error TYPE string.
    DATA(lt_bad) = VALUE lcl_batch_migration=>ty_selection(
      ( sign = 'I' option = 'CP' low = 'DEV/*' )
      ( sign = 'E' option = 'EQ' low = 'DEV/100' )
      ( sign = 'I' option = 'BT' low = 'DEV/100' high = 'DEV/200' )
      ( sign = 'I' option = 'EQ' low = 'DEV/10X' )
      ( sign = 'I' option = 'EQ' low = 'DEV100' )
      ( sign = 'I' option = 'EQ' low = 'DEV/100' high = 'DEV/200' ) ).
    LOOP AT lt_bad INTO DATA(ls_bad).
      lcl_batch_migration=>validate_selection(
        EXPORTING it_selection = VALUE #( ( sign = 'I' option = 'EQ' low = 'QAS/100' ) ( ls_bad ) )
        IMPORTING et_scopes = lt_scopes ev_error = lv_error ).
      cl_abap_unit_assert=>assert_not_initial( lv_error ).
      cl_abap_unit_assert=>assert_initial( lt_scopes ).
    ENDLOOP.
  ENDMETHOD.

  METHOD empty_selection.
    DATA lt_scopes TYPE lcl_batch_migration=>ty_scopes.
    DATA lv_error TYPE string.
    lcl_batch_migration=>validate_selection(
      EXPORTING it_selection = VALUE #( )
      IMPORTING et_scopes = lt_scopes ev_error = lv_error ).
    cl_abap_unit_assert=>assert_not_initial( lv_error ).
    cl_abap_unit_assert=>assert_initial( lt_scopes ).
    DATA(lt_steps) = lcl_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = lt_scopes iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD all_scopes.
    DATA(lt_steps) = lcl_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/100' ) ( 'DEV/200' ) ( 'QAS/100' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    DATA lv_copies TYPE i.
    DATA lv_index TYPE i.
    LOOP AT lt_steps INTO DATA(ls_step).
      lv_index = lv_index + 1.
      cl_abap_unit_assert=>assert_equals( act = ls_step-step_no exp = lv_index ).
      IF ls_step-action = 'COPY_ROLE'.
        lv_copies = lv_copies + 1.
      ENDIF.
      IF ls_step-system_id = 'DEV' AND ls_step-client_id = '200'.
        cl_abap_unit_assert=>assert_equals(
          act = xsdbool( ls_step-action <> 'ADD_DIRECT' ) exp = abap_true ).
      ENDIF.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( act = lv_copies exp = 3 ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'DEV'
      client_id = '200' action = 'REVIEW_HISTORY'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'QAS'
      client_id = '100' action = 'ADD_MEMBERSHIP' object_name = 'DEMO_REVIEW'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
  ENDMETHOD.

  METHOD collision_holds_all.
    DATA(lt_steps) = lcl_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/100' ) ( 'QAS/100' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_REVIEW' iv_date = '20260101' ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'DEV' status = 'HELD'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'QAS'
      action = 'CHECK_TARGET' status = 'BLOCKED'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    LOOP AT lt_steps INTO DATA(ls_step).
      cl_abap_unit_assert=>assert_equals(
        act = xsdbool( ls_step-status = 'BLOCKED' OR ls_step-status = 'HELD' ) exp = abap_true ).
    ENDLOOP.
  ENDMETHOD.

  METHOD missing_source.
    DELETE mt_roles WHERE system_id = 'QAS' AND role_name = 'DEMO_READER'.
    DATA(lt_steps) = lcl_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/100' ) ( 'QAS/100' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'QAS'
      action = 'CHECK_SOURCE' status = 'BLOCKED'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'DEV' status = 'HELD'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
  ENDMETHOD.

  METHOD unknown_scope.
    DATA(lt_steps) = lcl_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/999' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-client_id exp = '999' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD stable_order.
    DATA(lt_first) = lcl_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'QAS/100' ) ( 'DEV/100' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    DATA(lt_second) = lcl_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/100' ) ( 'QAS/100' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_first exp = lt_second ).
    cl_abap_unit_assert=>assert_equals( act = lt_first[ 1 ]-system_id exp = 'DEV' ).
  ENDMETHOD.

  METHOD explicit_client_zero.
    APPEND VALUE #( system_id = 'DEV' client_id = '000' role_name = 'DEMO_READER'
      role_kind = 'SINGLE' ) TO mt_roles.
    DATA(lt_steps) = lcl_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/000' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-client_id exp = '000' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-action exp = 'COPY_ROLE' ).
  ENDMETHOD.

  METHOD all_scopes_blocked.
    DATA(lt_steps) = lcl_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/100' ) ( 'QAS/100' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260230' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_steps ) exp = 2 ).
    LOOP AT lt_steps INTO DATA(ls_step).
      cl_abap_unit_assert=>assert_equals( act = ls_step-status exp = 'BLOCKED' ).
      cl_abap_unit_assert=>assert_equals( act = ls_step-action exp = 'CHECK_INPUT' ).
    ENDLOOP.
  ENDMETHOD.

  METHOD invalid_dependency_holds.
    INSERT VALUE #( system_id = 'DEV' client_id = '100'
      composite_name = 'DEMO_MISSING' member_name = 'DEMO_READER' ) INTO TABLE mt_links.
    DATA(lt_steps) = lcl_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/100' ) ( 'DEV/200' ) ( 'QAS/100' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_steps ) exp = 3 ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'DEV'
      client_id = '100' action = 'CHECK_MEMBERSHIP' status = 'BLOCKED'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    LOOP AT lt_steps INTO DATA(ls_step) WHERE status = 'HELD'.
      cl_abap_unit_assert=>assert_equals( act = ls_step-action exp = 'CHECK_SCOPE' ).
    ENDLOOP.
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'DEV'
      client_id = '200' status = 'HELD'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'QAS'
      client_id = '100' status = 'HELD'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
  ENDMETHOD.

  METHOD malformed_core_scope.
    DATA(lt_steps) = lcl_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/ABC' ) ( 'QAS/100' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY object_name = 'DEV/ABC' status = 'BLOCKED'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'QAS' status = 'HELD'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
  ENDMETHOD.
ENDCLASS.

CLASS lcl_transport DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_overview,
             system_id TYPE ty_role-system_id,
             client_id TYPE ty_role-client_id,
             request_id TYPE ty_request-request_id,
             purpose TYPE ty_request-purpose,
             release_status TYPE ty_request-release_status,
             predecessor TYPE ty_request-predecessor,
             target_system TYPE ty_import-target_system,
             target_client TYPE ty_import-target_client,
             route_pos TYPE i,
             import_status TYPE ty_import-import_status,
           END OF ty_overview,
           ty_overviews TYPE STANDARD TABLE OF ty_overview WITH EMPTY KEY.
    TYPES: BEGIN OF ty_check,
             system_id TYPE ty_role-system_id,
             client_id TYPE ty_role-client_id,
             request_id TYPE ty_request-request_id,
             predecessor TYPE ty_request-predecessor,
             old_role TYPE ty_role-role_name,
             new_role TYPE ty_role-role_name,
             target_system TYPE ty_import-target_system,
             target_client TYPE ty_import-target_client,
             route_pos TYPE i,
             status TYPE c LENGTH 12,
             note TYPE c LENGTH 120,
           END OF ty_check,
           ty_checks TYPE STANDARD TABLE OF ty_check WITH EMPTY KEY.
    CLASS-METHODS overview IMPORTING it_requests TYPE ty_requests
                                     it_imports TYPE ty_imports
                                     iv_system TYPE ty_role-system_id OPTIONAL
                                     iv_client TYPE ty_role-client_id OPTIONAL
                                     iv_request TYPE ty_request-request_id OPTIONAL
                           RETURNING VALUE(rt_rows) TYPE ty_overviews.
    CLASS-METHODS objects IMPORTING it_objects TYPE ty_cts_objects
                                    iv_system TYPE ty_role-system_id OPTIONAL
                                    iv_client TYPE ty_role-client_id OPTIONAL
                                    iv_request TYPE ty_request-request_id OPTIONAL
                                    iv_role TYPE ty_role-role_name OPTIONAL
                          RETURNING VALUE(rt_rows) TYPE ty_cts_objects.
    CLASS-METHODS check_delete IMPORTING it_requests TYPE ty_requests
                                         it_objects TYPE ty_cts_objects
                                         it_imports TYPE ty_imports
                                         iv_system TYPE ty_role-system_id
                                         iv_client TYPE ty_role-client_id
                                         iv_request TYPE ty_request-request_id
                                         iv_old TYPE ty_role-role_name
                                         iv_new TYPE ty_role-role_name
                               RETURNING VALUE(rt_rows) TYPE ty_checks.
ENDCLASS.

CLASS lcl_transport IMPLEMENTATION.
  METHOD overview.
    LOOP AT it_requests INTO DATA(ls_request).
      IF iv_system IS NOT INITIAL AND ls_request-system_id <> iv_system.
        CONTINUE.
      ENDIF.
      IF iv_client IS SUPPLIED AND ls_request-client_id <> iv_client.
        CONTINUE.
      ENDIF.
      IF iv_request IS NOT INITIAL AND ls_request-request_id <> iv_request.
        CONTINUE.
      ENDIF.
      DATA lv_has_import TYPE abap_bool.
      CLEAR lv_has_import.
      LOOP AT it_imports INTO DATA(ls_import) WHERE system_id = ls_request-system_id
        AND client_id = ls_request-client_id AND request_id = ls_request-request_id.
        DATA(ls_row) = CORRESPONDING ty_overview( ls_request ).
        ls_row-target_system = ls_import-target_system.
        ls_row-target_client = ls_import-target_client.
        ls_row-route_pos = ls_import-route_pos.
        ls_row-import_status = ls_import-import_status.
        IF ls_row-target_system IS INITIAL OR ls_row-route_pos <= 0
           OR ( ls_row-import_status <> 'IMPORTED' AND ls_row-import_status <> 'PENDING'
                AND ls_row-import_status <> 'FAILED' ).
          ls_row-import_status = 'UNKNOWN'.
        ENDIF.
        APPEND ls_row TO rt_rows.
        lv_has_import = abap_true.
      ENDLOOP.
      IF lv_has_import = abap_false.
        ls_row = CORRESPONDING ty_overview( ls_request ).
        ls_row-import_status = 'NO_RECORD'.
        APPEND ls_row TO rt_rows.
      ENDIF.
    ENDLOOP.
    SORT rt_rows BY system_id client_id request_id route_pos target_system target_client.
  ENDMETHOD.

  METHOD objects.
    LOOP AT it_objects INTO DATA(ls_object).
      IF iv_system IS NOT INITIAL AND ls_object-system_id <> iv_system.
        CONTINUE.
      ENDIF.
      IF iv_client IS SUPPLIED AND ls_object-client_id <> iv_client.
        CONTINUE.
      ENDIF.
      IF iv_request IS NOT INITIAL AND ls_object-request_id <> iv_request.
        CONTINUE.
      ENDIF.
      IF iv_role IS NOT INITIAL AND ls_object-role_name <> iv_role.
        CONTINUE.
      ENDIF.
      INSERT ls_object INTO TABLE rt_rows.
    ENDLOOP.
  ENDMETHOD.

  METHOD check_delete.
    DATA ls_base TYPE ty_check.
    ls_base-system_id = iv_system.
    ls_base-client_id = iv_client.
    ls_base-request_id = iv_request.
    ls_base-old_role = iv_old.
    ls_base-new_role = iv_new.
    ls_base-status = 'BLOCKED'.
    IF iv_system IS INITIAL OR iv_request IS INITIAL OR iv_old IS INITIAL
       OR iv_new IS INITIAL OR iv_old = iv_new.
      ls_base-note = 'Explicit source scope, deletion request and distinct role names required.'.
      APPEND ls_base TO rt_rows.
      RETURN.
    ENDIF.
    READ TABLE it_requests INTO DATA(ls_delete) WITH TABLE KEY
      system_id = iv_system client_id = iv_client request_id = iv_request.
    IF sy-subrc <> 0 OR ls_delete-purpose <> 'DELETE'.
      ls_base-note = 'Deletion request not found in explicit source scope.'.
      APPEND ls_base TO rt_rows.
      RETURN.
    ENDIF.
    ls_base-predecessor = ls_delete-predecessor.
    IF ls_delete-predecessor IS INITIAL OR ls_delete-predecessor = iv_request.
      ls_base-note = 'Distinct creation predecessor must be recorded.'.
      APPEND ls_base TO rt_rows.
      RETURN.
    ENDIF.
    READ TABLE it_requests INTO DATA(ls_create) WITH TABLE KEY
      system_id = iv_system client_id = iv_client request_id = ls_delete-predecessor.
    IF sy-subrc <> 0 OR ls_create-purpose <> 'CREATE'.
      ls_base-note = 'Creation predecessor missing or wrong purpose in same source scope.'.
      APPEND ls_base TO rt_rows.
      RETURN.
    ENDIF.
    IF ls_create-release_status <> 'RELEASED' OR ls_delete-release_status <> 'RELEASED'.
      ls_base-note = 'Both request release statuses must be recorded as RELEASED for import review.'.
      APPEND ls_base TO rt_rows.
      RETURN.
    ENDIF.
    READ TABLE it_objects INTO DATA(ls_old) WITH TABLE KEY system_id = iv_system
      client_id = iv_client request_id = iv_request role_name = iv_old.
    IF sy-subrc <> 0 OR ls_old-intention <> 'DELETE' OR ls_old-object_kind <> 'SINGLE'.
      ls_base-note = 'Expected old single-role deletion object not recorded.'.
      APPEND ls_base TO rt_rows.
      RETURN.
    ENDIF.
    READ TABLE it_objects INTO DATA(ls_new) WITH TABLE KEY system_id = iv_system
      client_id = iv_client request_id = ls_create-request_id role_name = iv_new.
    IF sy-subrc <> 0 OR ls_new-intention <> 'UPSERT' OR ls_new-object_kind <> 'SINGLE'.
      ls_base-note = 'Expected new single-role creation object not recorded.'.
      APPEND ls_base TO rt_rows.
      RETURN.
    ENDIF.

    DATA lt_delete_route TYPE STANDARD TABLE OF ty_import WITH EMPTY KEY.
    LOOP AT it_imports INTO DATA(ls_import) WHERE system_id = iv_system
      AND client_id = iv_client AND request_id = iv_request.
      APPEND ls_import TO lt_delete_route.
    ENDLOOP.
    SORT lt_delete_route BY route_pos target_system target_client.
    IF lt_delete_route IS INITIAL.
      ls_base-note = 'No deletion target records; missing evidence is not success.'.
      APPEND ls_base TO rt_rows.
      RETURN.
    ENDIF.

    DATA lv_expected_pos TYPE i.
    DATA lv_route_valid TYPE abap_bool VALUE abap_true.
    LOOP AT lt_delete_route INTO ls_import.
      lv_expected_pos = lv_expected_pos + 1.
      IF ls_import-route_pos <> lv_expected_pos OR ls_import-target_system IS INITIAL.
        lv_route_valid = abap_false.
      ENDIF.
    ENDLOOP.
    DATA lv_create_count TYPE i.
    LOOP AT it_imports TRANSPORTING NO FIELDS WHERE system_id = iv_system
      AND client_id = iv_client AND request_id = ls_create-request_id.
      lv_create_count = lv_create_count + 1.
    ENDLOOP.
    IF lv_create_count <> lines( lt_delete_route ).
      lv_route_valid = abap_false.
    ENDIF.
    LOOP AT lt_delete_route INTO ls_import.
      READ TABLE it_imports INTO DATA(ls_prior) WITH TABLE KEY system_id = iv_system
        client_id = iv_client request_id = ls_create-request_id
        target_system = ls_import-target_system target_client = ls_import-target_client.
      IF sy-subrc <> 0 OR ls_prior-route_pos <> ls_import-route_pos.
        lv_route_valid = abap_false.
      ENDIF.
    ENDLOOP.

    DATA lv_prior_ok TYPE abap_bool VALUE abap_true.
    LOOP AT lt_delete_route INTO ls_import.
      DATA(ls_check) = ls_base.
      ls_check-target_system = ls_import-target_system.
      ls_check-target_client = ls_import-target_client.
      ls_check-route_pos = ls_import-route_pos.
      READ TABLE it_imports INTO ls_prior WITH TABLE KEY system_id = iv_system
        client_id = iv_client request_id = ls_create-request_id
        target_system = ls_import-target_system target_client = ls_import-target_client.
      IF lv_route_valid = abap_false.
        ls_check-note = 'Route evidence incomplete, duplicated or mismatched; review all targets.'.
      ELSEIF ls_prior-import_status <> 'IMPORTED'.
        ls_check-note = 'Creation import not recorded as successful at this exact target.'.
      ELSEIF lv_prior_ok = abap_false.
        ls_check-note = 'Earlier deletion target has incomplete or inconsistent evidence.'.
      ELSEIF ls_import-import_status <> 'PENDING' AND ls_import-import_status <> 'IMPORTED'.
        ls_check-note = 'Deletion import failed or has unknown state; investigate.'.
      ELSE.
        ls_check-status = 'MANUAL'.
        ls_check-note = 'Demo evidence matches; real approval, dependency and timing checks still required.'.
      ENDIF.
      APPEND ls_check TO rt_rows.
      IF ls_check-status = 'BLOCKED' OR ls_import-import_status <> 'IMPORTED'.
        lv_prior_ok = abap_false.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_transport DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mt_requests TYPE ty_requests.
    DATA mt_objects TYPE ty_cts_objects.
    DATA mt_imports TYPE ty_imports.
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
    METHODS check_demo RETURNING VALUE(rt_rows) TYPE lcl_transport=>ty_checks.
ENDCLASS.

CLASS ltc_transport IMPLEMENTATION.
  METHOD setup.
    DATA(lo_demo) = NEW lcl_demo( ).
    mt_requests = lo_demo->lif_inventory~list_requests( ).
    mt_objects = lo_demo->lif_inventory~list_cts_objects( ).
    mt_imports = lo_demo->lif_inventory~list_imports( ).
  ENDMETHOD.

  METHOD check_demo.
    rt_rows = lcl_transport=>check_delete(
      it_requests = mt_requests it_objects = mt_objects it_imports = mt_imports
      iv_system = 'DEV' iv_client = '100' iv_request = 'DEVK900002'
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' ).
  ENDMETHOD.

  METHOD overview_all.
    DATA(lt_rows) = lcl_transport=>overview( it_requests = mt_requests it_imports = mt_imports ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 5 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 5 ]-import_status exp = 'NO_RECORD' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-import_status exp = 'IMPORTED' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 2 ]-import_status exp = 'PENDING' ).
  ENDMETHOD.

  METHOD exact_scope.
    DATA(lt_rows) = lcl_transport=>overview(
      it_requests = mt_requests it_imports = mt_imports
      iv_system = 'DEV' iv_client = '200' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-request_id exp = 'DEVK900003' ).
    cl_abap_unit_assert=>assert_initial( lcl_transport=>overview(
      it_requests = mt_requests it_imports = mt_imports
      iv_system = 'DEV' iv_client = '000' ) ).
  ENDMETHOD.

  METHOD object_lookup.
    DATA(lt_rows) = lcl_transport=>objects(
      it_objects = mt_objects iv_system = 'DEV' iv_client = '100'
      iv_request = 'DEVK900001' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 2 ).
    lt_rows = lcl_transport=>objects( it_objects = mt_objects iv_role = 'DEMO_READER' ).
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
    DATA(lt_overview) = lcl_transport=>overview(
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
    DATA(lt_rows) = lcl_transport=>check_delete(
      it_requests = mt_requests it_objects = mt_objects it_imports = mt_imports
      iv_system = 'DEV' iv_client = '200' iv_request = 'DEVK900002'
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.
ENDCLASS.

DATA gv_scope TYPE lcl_batch_migration=>ty_scope_key.

PARAMETERS: p_sys TYPE c LENGTH 3,
            p_clnt TYPE c LENGTH 3,
            p_role TYPE c LENGTH 30.
PARAMETERS: p_list RADIOBUTTON GROUP md DEFAULT 'X',
            p_usage RADIOBUTTON GROUP md,
            p_memb RADIOBUTTON GROUP md,
            p_assign RADIOBUTTON GROUP md,
* BEGIN OPTIONAL TREE
            p_tree RADIOBUTTON GROUP md,
* END OPTIONAL TREE
            p_cmp RADIOBUTTON GROUP md,
            p_plan RADIOBUTTON GROUP md,
            p_batch RADIOBUTTON GROUP md,
            p_cts RADIOBUTTON GROUP md,
            p_ctobj RADIOBUTTON GROUP md,
            p_ctchk RADIOBUTTON GROUP md.
SELECT-OPTIONS s_scope FOR gv_scope NO INTERVALS.
PARAMETERS: p_user TYPE ty_assignment-user_name,
            p_date TYPE d DEFAULT sy-datum,
            p_rsys TYPE c LENGTH 3,
            p_rclnt TYPE c LENGTH 3,
            p_new TYPE ty_role-role_name.
PARAMETERS: p_audit AS CHECKBOX,
            p_self AS CHECKBOX,
            p_dec TYPE c LENGTH 1,
            p_reason TYPE lcl_demo_audit=>ty_reason.
PARAMETERS p_req TYPE ty_request-request_id.

* BEGIN OPTIONAL TREE
DATA go_explorer TYPE REF TO lcl_explorer.

AT SELECTION-SCREEN OUTPUT.
  IF go_explorer IS BOUND.
    go_explorer->release_controls( ).
    CLEAR go_explorer.
  ENDIF.

* END OPTIONAL TREE
START-OF-SELECTION.
  IF p_cts = abap_false AND p_ctobj = abap_false AND p_ctchk = abap_false
     AND p_req IS NOT INITIAL.
    MESSAGE 'Clear request field outside transport modes' TYPE 'E'.
  ENDIF.
  IF p_batch = abap_false AND s_scope[] IS NOT INITIAL.
    MESSAGE 'Clear batch scope selection outside batch mode' TYPE 'E'.
  ENDIF.
  IF p_audit = abap_true AND p_plan = abap_false.
    MESSAGE 'Demo audit is available only in migration preview mode' TYPE 'E'.
  ENDIF.
  IF p_audit = abap_false AND ( p_self = abap_true OR p_dec IS NOT INITIAL OR p_reason IS NOT INITIAL ).
    MESSAGE 'Enable demo audit or clear its decision fields' TYPE 'E'.
  ENDIF.
  IF p_audit = abap_true AND p_dec IS INITIAL AND ( p_self = abap_true OR p_reason IS NOT INITIAL ).
    MESSAGE 'Choose A or R, or clear actor and reason for submission only' TYPE 'E'.
  ENDIF.
  IF p_plan = abap_false AND p_batch = abap_false AND p_ctchk = abap_false AND p_new IS NOT INITIAL.
    MESSAGE 'Clear new role field outside migration preview modes' TYPE 'E'.
  ENDIF.
  IF p_cmp = abap_false AND ( p_rsys IS NOT INITIAL OR p_rclnt IS NOT INITIAL ).
    MESSAGE 'Clear comparison target fields outside comparison mode' TYPE 'E'.
  ENDIF.
  DATA(lo_search) = NEW lcl_search( NEW lcl_demo( ) ).
  IF p_assign = abap_true.
    IF p_role IS INITIAL AND p_user IS INITIAL.
      MESSAGE 'Enter an exact role or user name for assignment analysis' TYPE 'E'.
    ENDIF.
    IF lcl_assignments=>valid_date( p_date ) = abap_false.
      MESSAGE 'Enter a valid reference date' TYPE 'E'.
    ENDIF.
    IF ( p_sys IS INITIAL AND p_clnt IS NOT INITIAL )
       OR ( p_sys IS NOT INITIAL AND p_clnt IS INITIAL ).
      MESSAGE 'Enter both system and client or leave both empty' TYPE 'E'.
    ENDIF.
    DATA(lo_assignment_demo) = NEW lcl_demo( ).
    DATA(lt_assignment_roles) = lo_assignment_demo->lif_inventory~list_roles( ).
    DATA(lt_assignments) = lo_assignment_demo->lif_inventory~list_assignments( ).
    DATA lt_assignment_rows TYPE lcl_assignments=>ty_rows.
    DATA lv_assignment_scope TYPE string.
    IF p_sys IS INITIAL.
      lv_assignment_scope = 'all demo scopes'.
      lt_assignment_rows = lcl_assignments=>find(
        it_roles = lt_assignment_roles it_assignments = lt_assignments
        iv_as_of = p_date iv_user = p_user iv_role = p_role ).
    ELSE.
      IF strlen( p_clnt ) <> 3 OR p_clnt CN '0123456789'.
        MESSAGE 'Enter a three-digit client' TYPE 'E'.
      ENDIF.
      DATA lv_assignment_client TYPE ty_role-client_id.
      lv_assignment_client = p_clnt.
      READ TABLE lt_assignment_roles TRANSPORTING NO FIELDS
        WITH KEY system_id = p_sys client_id = lv_assignment_client.
      IF sy-subrc <> 0.
        MESSAGE 'Unknown system/client in synthetic inventory' TYPE 'E'.
      ENDIF.
      lv_assignment_scope = |{ p_sys }/{ p_clnt }|.
      lt_assignment_rows = lcl_assignments=>find(
        it_roles = lt_assignment_roles it_assignments = lt_assignments
        iv_as_of = p_date iv_user = p_user iv_role = p_role
        iv_system = p_sys iv_client = lv_assignment_client ).
    ENDIF.
    IF lt_assignment_rows IS INITIAL.
      MESSAGE 'No matching demo assignment records' TYPE 'S'.
    ENDIF.
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_assign_alv)
                                CHANGING t_table = lt_assignment_rows ).
        DATA(lv_assign_title) = CONV lvc_title( |Demo assignments: { lv_assignment_scope } @ { p_date DATE = ISO }| ).
        lo_assign_alv->get_display_settings( )->set_list_header( lv_assign_title ).
        lo_assign_alv->get_functions( )->set_all( abap_true ).
        lo_assign_alv->get_columns( )->set_optimize( abap_true ).
        lo_assign_alv->display( ).
      CATCH cx_salv_msg INTO DATA(lx_assign_error).
        MESSAGE lx_assign_error->get_text( ) TYPE 'E'.
    ENDTRY.
    RETURN.
  ENDIF.
  IF p_user IS NOT INITIAL.
    MESSAGE 'User filter is available only in assignment mode' TYPE 'E'.
  ENDIF.
  IF p_cts = abap_true OR p_ctobj = abap_true OR p_ctchk = abap_true.
    IF ( p_sys IS INITIAL AND p_clnt IS NOT INITIAL )
       OR ( p_sys IS NOT INITIAL AND p_clnt IS INITIAL ).
      MESSAGE 'Enter both source system and client or leave both empty' TYPE 'E'.
    ENDIF.
    DATA lv_ct_client TYPE ty_role-client_id.
    IF p_sys IS NOT INITIAL.
      IF strlen( p_clnt ) <> 3 OR p_clnt CN '0123456789'.
        MESSAGE 'Enter a three-digit client' TYPE 'E'.
      ENDIF.
      lv_ct_client = p_clnt.
    ENDIF.
    DATA(lo_ct_demo) = NEW lcl_demo( ).
    DATA(lt_requests) = lo_ct_demo->lif_inventory~list_requests( ).
    DATA(lt_ct_objects) = lo_ct_demo->lif_inventory~list_cts_objects( ).
    DATA(lt_imports) = lo_ct_demo->lif_inventory~list_imports( ).
    IF p_cts = abap_true.
      IF p_role IS NOT INITIAL.
        MESSAGE 'Role filter is available in transport object or check mode' TYPE 'E'.
      ENDIF.
      DATA lt_overview TYPE lcl_transport=>ty_overviews.
      IF p_sys IS INITIAL.
        lt_overview = lcl_transport=>overview(
          it_requests = lt_requests it_imports = lt_imports iv_request = p_req ).
      ELSE.
        lt_overview = lcl_transport=>overview(
          it_requests = lt_requests it_imports = lt_imports iv_request = p_req
          iv_system = p_sys iv_client = lv_ct_client ).
      ENDIF.
      IF lt_overview IS INITIAL.
        MESSAGE 'No matching synthetic transport requests' TYPE 'S'.
      ENDIF.
      TRY.
          cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_cts_alv)
                                  CHANGING t_table = lt_overview ).
          lo_cts_alv->get_display_settings( )->set_list_header( 'BasisDesk - DEMO transport inventory' ).
          lo_cts_alv->get_functions( )->set_all( abap_true ).
          lo_cts_alv->get_columns( )->set_optimize( abap_true ).
          lo_cts_alv->display( ).
        CATCH cx_salv_msg INTO DATA(lx_cts_error).
          MESSAGE lx_cts_error->get_text( ) TYPE 'E'.
      ENDTRY.
    ELSEIF p_ctobj = abap_true.
      DATA lt_object_rows TYPE STANDARD TABLE OF ty_cts_object WITH EMPTY KEY.
      IF p_sys IS INITIAL.
        lt_object_rows = lcl_transport=>objects(
          it_objects = lt_ct_objects iv_request = p_req iv_role = p_role ).
      ELSE.
        lt_object_rows = lcl_transport=>objects(
          it_objects = lt_ct_objects iv_request = p_req iv_role = p_role
          iv_system = p_sys iv_client = lv_ct_client ).
      ENDIF.
      IF lt_object_rows IS INITIAL.
        MESSAGE 'No matching synthetic transport objects' TYPE 'S'.
      ENDIF.
      TRY.
          cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_ctobj_alv)
                                  CHANGING t_table = lt_object_rows ).
          lo_ctobj_alv->get_display_settings( )->set_list_header( 'BasisDesk - DEMO transport objects' ).
          lo_ctobj_alv->get_functions( )->set_all( abap_true ).
          lo_ctobj_alv->get_columns( )->set_optimize( abap_true ).
          lo_ctobj_alv->display( ).
        CATCH cx_salv_msg INTO DATA(lx_ctobj_error).
          MESSAGE lx_ctobj_error->get_text( ) TYPE 'E'.
      ENDTRY.
    ELSE.
      IF p_sys IS INITIAL OR p_req IS INITIAL OR p_role IS INITIAL OR p_new IS INITIAL.
        MESSAGE 'Enter source scope, deletion request and old/new role' TYPE 'E'.
      ENDIF.
      DATA(lt_ct_checks) = lcl_transport=>check_delete(
        it_requests = lt_requests it_objects = lt_ct_objects it_imports = lt_imports
        iv_system = p_sys iv_client = lv_ct_client iv_request = p_req
        iv_old = p_role iv_new = p_new ).
      TRY.
          cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_ctchk_alv)
                                  CHANGING t_table = lt_ct_checks ).
          lo_ctchk_alv->get_display_settings( )->set_list_header( 'BasisDesk - DEMO import evidence only' ).
          lo_ctchk_alv->get_functions( )->set_all( abap_true ).
          lo_ctchk_alv->get_columns( )->set_optimize( abap_true ).
          lo_ctchk_alv->display( ).
        CATCH cx_salv_msg INTO DATA(lx_ctchk_error).
          MESSAGE lx_ctchk_error->get_text( ) TYPE 'E'.
      ENDTRY.
    ENDIF.
    RETURN.
  ENDIF.
  IF p_batch = abap_true.
    IF p_sys IS NOT INITIAL OR p_clnt IS NOT INITIAL.
      MESSAGE 'Use S_SCOPE only for batch system/client selection' TYPE 'E'.
    ENDIF.
    IF p_role IS INITIAL OR p_new IS INITIAL
       OR lcl_assignments=>valid_date( p_date ) = abap_false.
      MESSAGE 'Enter old/new role and valid key date' TYPE 'E'.
    ENDIF.
    DATA lt_batch_scopes TYPE lcl_batch_migration=>ty_scopes.
    DATA lv_scope_error TYPE string.
    lcl_batch_migration=>validate_selection(
      EXPORTING it_selection = s_scope[]
      IMPORTING et_scopes = lt_batch_scopes ev_error = lv_scope_error ).
    IF lv_scope_error IS NOT INITIAL.
      MESSAGE lv_scope_error TYPE 'E'.
    ENDIF.
    DATA(lo_batch_demo) = NEW lcl_demo( ).
    DATA(lt_batch_steps) = lcl_batch_migration=>preview(
      it_roles = lo_batch_demo->lif_inventory~list_roles( )
      it_links = lo_batch_demo->lif_inventory~list_memberships( )
      it_assignments = lo_batch_demo->lif_inventory~list_assignments( )
      it_scopes = lt_batch_scopes iv_old = p_role iv_new = p_new iv_date = p_date ).
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_batch_alv)
                                CHANGING t_table = lt_batch_steps ).
        lo_batch_alv->get_display_settings( )->set_list_header( 'BasisDesk - batch PREVIEW only' ).
        lo_batch_alv->get_functions( )->set_all( abap_true ).
        lo_batch_alv->get_columns( )->set_optimize( abap_true ).
        lo_batch_alv->display( ).
      CATCH cx_salv_msg INTO DATA(lx_batch_error).
        MESSAGE lx_batch_error->get_text( ) TYPE 'E'.
    ENDTRY.
    RETURN.
  ENDIF.
  IF p_plan = abap_true.
    IF p_sys IS INITIAL OR strlen( p_clnt ) <> 3 OR p_clnt CN '0123456789'
       OR p_role IS INITIAL OR p_new IS INITIAL
       OR lcl_assignments=>valid_date( p_date ) = abap_false.
      MESSAGE 'Enter explicit system/client, old/new role and valid key date' TYPE 'E'.
    ENDIF.
    DATA(lo_plan_demo) = NEW lcl_demo( ).
    DATA(lt_plan) = lcl_migration=>preview(
      it_roles = lo_plan_demo->lif_inventory~list_roles( )
      it_links = lo_plan_demo->lif_inventory~list_memberships( )
      it_assignments = lo_plan_demo->lif_inventory~list_assignments( )
      iv_system = p_sys iv_client = CONV #( p_clnt )
      iv_old = p_role iv_new = p_new iv_date = p_date ).
    DATA lo_audit TYPE REF TO lcl_demo_audit.
    IF p_audit = abap_true.
      lo_audit = NEW lcl_demo_audit( lt_plan ).
    ENDIF.
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_plan_alv)
                                CHANGING t_table = lt_plan ).
        lo_plan_alv->get_display_settings( )->set_list_header( 'BasisDesk - migration PREVIEW only' ).
        lo_plan_alv->get_functions( )->set_all( abap_true ).
        lo_plan_alv->get_columns( )->set_optimize( abap_true ).
        lo_plan_alv->display( ).
      CATCH cx_salv_msg INTO DATA(lx_plan_error).
        MESSAGE lx_plan_error->get_text( ) TYPE 'E'.
    ENDTRY.
    IF lo_audit IS BOUND.
      IF p_dec IS NOT INITIAL.
        DATA(lv_actor) = lcl_demo_audit=>c_reviewer.
        IF p_self = abap_true.
          lv_actor = lcl_demo_audit=>c_author.
        ENDIF.
        DATA(lt_current_plan) = lcl_migration=>preview(
          it_roles = lo_plan_demo->lif_inventory~list_roles( )
          it_links = lo_plan_demo->lif_inventory~list_memberships( )
          it_assignments = lo_plan_demo->lif_inventory~list_assignments( )
          iv_system = p_sys iv_client = CONV #( p_clnt )
          iv_old = p_role iv_new = p_new iv_date = p_date ).
        DATA(lv_decision_ok) = lo_audit->decide(
          it_current = lt_current_plan iv_actor = lv_actor
          iv_decision = p_dec iv_reason = p_reason ).
        IF lv_decision_ok = abap_false.
          MESSAGE 'Demo decision refused; see history' TYPE 'S' DISPLAY LIKE 'W'.
        ENDIF.
      ENDIF.
      DATA(lt_history) = lo_audit->history( ).
      TRY.
          cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_history_alv)
                                  CHANGING t_table = lt_history ).
          lo_history_alv->get_display_settings( )->set_list_header( 'BasisDesk - DEMO audit, not SAP approval' ).
          lo_history_alv->get_functions( )->set_all( abap_true ).
          lo_history_alv->get_columns( )->set_optimize( abap_true ).
          lo_history_alv->display( ).
        CATCH cx_salv_msg INTO DATA(lx_history_error).
          MESSAGE lx_history_error->get_text( ) TYPE 'E'.
      ENDTRY.
    ENDIF.
    RETURN.
  ENDIF.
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
  IF p_usage = abap_true OR p_memb = abap_true.
    IF p_role IS INITIAL.
      MESSAGE 'Enter an exact role name for membership analysis' TYPE 'E'.
    ENDIF.
    IF ( p_sys IS INITIAL AND p_clnt IS NOT INITIAL )
       OR ( p_sys IS NOT INITIAL AND p_clnt IS INITIAL ).
      MESSAGE 'Enter both system and client or leave both empty' TYPE 'E'.
    ENDIF.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_inventory) = lo_demo->lif_inventory~list_roles( ).
    DATA(lt_links) = lo_demo->lif_inventory~list_memberships( ).
    DATA lt_members TYPE lcl_memberships=>ty_rows.
    IF p_sys IS INITIAL.
      lt_members = lcl_memberships=>find(
        it_roles = lt_inventory it_links = lt_links iv_role = p_role iv_reverse = p_usage ).
    ELSE.
      IF strlen( p_clnt ) <> 3 OR p_clnt CN '0123456789'.
        MESSAGE 'Enter a three-digit client' TYPE 'E'.
      ENDIF.
      DATA lv_client TYPE ty_role-client_id.
      lv_client = p_clnt.
      READ TABLE lt_inventory TRANSPORTING NO FIELDS
        WITH KEY system_id = p_sys client_id = lv_client.
      IF sy-subrc <> 0.
        MESSAGE 'Unknown system/client in synthetic inventory' TYPE 'E'.
      ENDIF.
      lt_members = lcl_memberships=>find(
        it_roles = lt_inventory it_links = lt_links iv_role = p_role iv_reverse = p_usage
        iv_system = p_sys iv_client = lv_client ).
    ENDIF.
    DATA lv_scope TYPE string.
    IF p_sys IS INITIAL.
      lv_scope = 'all demo scopes'.
    ELSE.
      lv_scope = |{ p_sys }/{ p_clnt }|.
    ENDIF.
    DATA lv_mode TYPE string.
    IF p_usage = abap_true.
      lv_mode = 'Where-used'.
    ELSE.
      lv_mode = 'Members'.
    ENDIF.
    DATA(lv_members_header) = CONV lvc_title( |{ lv_mode }: { p_role } ({ lv_scope })| ).
    IF lt_members IS INITIAL.
      MESSAGE 'No matching demo membership links' TYPE 'S'.
    ENDIF.
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_members_alv)
                                CHANGING t_table = lt_members ).
        lo_members_alv->get_display_settings( )->set_list_header( lv_members_header ).
        lo_members_alv->get_functions( )->set_all( abap_true ).
        lo_members_alv->get_columns( )->set_optimize( abap_true ).
        lo_members_alv->display( ).
      CATCH cx_salv_msg INTO DATA(lx_members_error).
        MESSAGE lx_members_error->get_text( ) TYPE 'E'.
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
* BEGIN OPTIONAL TREE
  IF p_tree = abap_true AND sy-batch = abap_false.
    go_explorer = NEW lcl_explorer( ).
    IF go_explorer->show( lt_result ) = abap_true.
      WRITE 'BasisDesk - synthetic demo only'.
      RETURN.
    ENDIF.
    MESSAGE 'Tree unavailable. Showing role inventory.' TYPE 'S' DISPLAY LIKE 'W'.
  ENDIF.
* END OPTIONAL TREE
  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_alv)
                             CHANGING t_table = lt_result ).
      lo_alv->get_display_settings( )->set_list_header( 'BasisDesk - synthetic demo only' ).
      lo_alv->get_functions( )->set_all( abap_true ).
      lo_alv->display( ).
    CATCH cx_salv_msg INTO DATA(lx_error).
      MESSAGE lx_error->get_text( ) TYPE 'E'.
  ENDTRY.

