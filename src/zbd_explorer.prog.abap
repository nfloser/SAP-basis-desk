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

INTERFACE lif_inventory.
  METHODS list_roles RETURNING VALUE(rt_roles) TYPE ty_roles.
  METHODS list_memberships RETURNING VALUE(rt_links) TYPE ty_memberships.
  METHODS list_assignments RETURNING VALUE(rt_assignments) TYPE ty_assignments.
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
            p_cmp RADIOBUTTON GROUP md.
PARAMETERS: p_user TYPE ty_assignment-user_name,
            p_date TYPE d DEFAULT sy-datum,
            p_rsys TYPE c LENGTH 3,
            p_rclnt TYPE c LENGTH 3.

* BEGIN OPTIONAL TREE
DATA go_explorer TYPE REF TO lcl_explorer.

AT SELECTION-SCREEN OUTPUT.
  IF go_explorer IS BOUND.
    go_explorer->release_controls( ).
    CLEAR go_explorer.
  ENDIF.

* END OPTIONAL TREE
START-OF-SELECTION.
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

