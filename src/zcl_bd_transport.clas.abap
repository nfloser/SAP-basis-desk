CLASS zcl_bd_transport DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_overview,
             system_id TYPE zif_bd_types=>ty_role-system_id,
             client_id TYPE zif_bd_types=>ty_role-client_id,
             request_id TYPE zif_bd_types=>ty_request-request_id,
             purpose TYPE zif_bd_types=>ty_request-purpose,
             release_status TYPE zif_bd_types=>ty_request-release_status,
             predecessor TYPE zif_bd_types=>ty_request-predecessor,
             target_system TYPE zif_bd_types=>ty_import-target_system,
             target_client TYPE zif_bd_types=>ty_import-target_client,
             route_pos TYPE i,
             import_status TYPE zif_bd_types=>ty_import-import_status,
           END OF ty_overview,
           ty_overviews TYPE STANDARD TABLE OF ty_overview WITH EMPTY KEY.
    TYPES: BEGIN OF ty_check,
             system_id TYPE zif_bd_types=>ty_role-system_id,
             client_id TYPE zif_bd_types=>ty_role-client_id,
             request_id TYPE zif_bd_types=>ty_request-request_id,
             predecessor TYPE zif_bd_types=>ty_request-predecessor,
             old_role TYPE zif_bd_types=>ty_role-role_name,
             new_role TYPE zif_bd_types=>ty_role-role_name,
             target_system TYPE zif_bd_types=>ty_import-target_system,
             target_client TYPE zif_bd_types=>ty_import-target_client,
             route_pos TYPE i,
             status TYPE c LENGTH 12,
             note TYPE c LENGTH 120,
           END OF ty_check,
           ty_checks TYPE STANDARD TABLE OF ty_check WITH EMPTY KEY.
    CLASS-METHODS overview IMPORTING it_requests TYPE zif_bd_types=>ty_requests
                                     it_imports TYPE zif_bd_types=>ty_imports
                                     iv_system TYPE zif_bd_types=>ty_role-system_id OPTIONAL
                                     iv_client TYPE zif_bd_types=>ty_role-client_id OPTIONAL
                                     iv_request TYPE zif_bd_types=>ty_request-request_id OPTIONAL
                           RETURNING VALUE(rt_rows) TYPE ty_overviews.
    CLASS-METHODS objects IMPORTING it_objects TYPE zif_bd_types=>ty_cts_objects
                                    iv_system TYPE zif_bd_types=>ty_role-system_id OPTIONAL
                                    iv_client TYPE zif_bd_types=>ty_role-client_id OPTIONAL
                                    iv_request TYPE zif_bd_types=>ty_request-request_id OPTIONAL
                                    iv_role TYPE zif_bd_types=>ty_role-role_name OPTIONAL
                          RETURNING VALUE(rt_rows) TYPE zif_bd_types=>ty_cts_objects.
    CLASS-METHODS check_delete IMPORTING it_requests TYPE zif_bd_types=>ty_requests
                                         it_objects TYPE zif_bd_types=>ty_cts_objects
                                         it_imports TYPE zif_bd_types=>ty_imports
                                         iv_system TYPE zif_bd_types=>ty_role-system_id
                                         iv_client TYPE zif_bd_types=>ty_role-client_id
                                         iv_request TYPE zif_bd_types=>ty_request-request_id
                                         iv_old TYPE zif_bd_types=>ty_role-role_name
                                         iv_new TYPE zif_bd_types=>ty_role-role_name
                               RETURNING VALUE(rt_rows) TYPE ty_checks.
ENDCLASS.

CLASS zcl_bd_transport IMPLEMENTATION.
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

    DATA lt_delete_route TYPE STANDARD TABLE OF zif_bd_types=>ty_import WITH EMPTY KEY.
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
