CLASS zcl_bd_revision_cts DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_row.
             INCLUDE TYPE zcl_bd_transport=>ty_check.
    TYPES:   revision TYPE i,
             item_id TYPE i,
             key_date TYPE d,
             submission_state TYPE zcl_bd_demo_audit=>ty_state,
           END OF ty_row,
           ty_rows TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.
    CLASS-METHODS inspect
      IMPORTING io_review TYPE REF TO zcl_bd_basket_review
                iv_revision TYPE i
                it_requests TYPE zif_bd_types=>ty_requests
                it_objects TYPE zif_bd_types=>ty_cts_objects
                it_imports TYPE zif_bd_types=>ty_imports
      RETURNING VALUE(rt_rows) TYPE ty_rows.
ENDCLASS.

CLASS zcl_bd_revision_cts IMPLEMENTATION.
  METHOD inspect.
    DATA ls_base TYPE ty_row.
    ls_base-revision = iv_revision.
    ls_base-status = 'BLOCKED'.
    IF io_review IS NOT BOUND.
      ls_base-note = 'No review archive available.'.
      APPEND ls_base TO rt_rows.
      RETURN.
    ENDIF.
    DATA(ls_revision) = io_review->revision( iv_revision ).
    ls_base-submission_state = ls_revision-submission_state.
    IF ls_revision-revision = 0 OR ls_revision-items IS INITIAL.
      ls_base-note = 'Unknown or empty submitted revision.'.
      APPEND ls_base TO rt_rows.
      RETURN.
    ENDIF.
    LOOP AT ls_revision-items INTO DATA(ls_item).
      DATA(ls_row) = ls_base.
      MOVE-CORRESPONDING ls_item TO ls_row.
      IF ls_revision-submission_state <> 'OPEN'.
        ls_row-note = 'Revision was blocked on submission; no transport correlation.'.
        APPEND ls_row TO rt_rows.
        CONTINUE.
      ENDIF.
      DATA lv_count TYPE i.
      DATA ls_delete TYPE zif_bd_types=>ty_request.
      CLEAR: lv_count, ls_delete.
      LOOP AT it_objects INTO DATA(ls_obj)
        WHERE system_id = ls_item-system_id AND client_id = ls_item-client_id
          AND role_name = ls_item-old_role AND intention = 'DELETE'.
        READ TABLE it_requests INTO DATA(ls_request) WITH TABLE KEY
          system_id = ls_item-system_id client_id = ls_item-client_id
          request_id = ls_obj-request_id.
        " Count all recorded deletion intentions, even if request metadata is defective.
        lv_count = lv_count + 1.
        IF sy-subrc = 0.
          ls_delete = ls_request.
        ENDIF.
      ENDLOOP.
      IF lv_count <> 1 OR ls_delete-request_id IS INITIAL.
        ls_row-note = 'Missing or ambiguous deletion request evidence in exact source scope.'.
        APPEND ls_row TO rt_rows.
        CONTINUE.
      ENDIF.
      ls_row-request_id = ls_delete-request_id.
      ls_row-predecessor = ls_delete-predecessor.
      DATA(lt_checks) = zcl_bd_transport=>check_delete(
        it_requests = it_requests it_objects = it_objects it_imports = it_imports
        iv_system = ls_item-system_id iv_client = ls_item-client_id
        iv_request = ls_delete-request_id iv_old = ls_item-old_role iv_new = ls_item-new_role ).
      DATA lv_missing TYPE abap_bool.
      CLEAR lv_missing.
      LOOP AT ls_revision-preview INTO DATA(ls_step)
        WHERE item_id = ls_item-item_id AND action = 'ADD_MEMBERSHIP'.
        READ TABLE it_objects INTO ls_obj WITH TABLE KEY
          system_id = ls_item-system_id client_id = ls_item-client_id
          request_id = ls_delete-predecessor role_name = ls_step-object_name.
        IF sy-subrc <> 0 OR ls_obj-object_kind <> 'COMPOSITE' OR ls_obj-intention <> 'UPSERT'.
          lv_missing = abap_true.
        ENDIF.
      ENDLOOP.
      IF lt_checks IS INITIAL.
        ls_row-note = 'No transport check result; missing evidence is not success.'.
        APPEND ls_row TO rt_rows.
        CONTINUE.
      ENDIF.
      LOOP AT lt_checks INTO DATA(ls_check).
        DATA(ls_result) = ls_row.
        MOVE-CORRESPONDING ls_check TO ls_result.
        IF lv_missing = abap_true AND ls_result-status = 'MANUAL'.
          ls_result-status = 'BLOCKED'.
          ls_result-note = 'Creation request lacks expected changed composite object evidence.'.
        ENDIF.
        APPEND ls_result TO rt_rows.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
