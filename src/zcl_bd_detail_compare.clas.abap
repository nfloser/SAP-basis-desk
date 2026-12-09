CLASS zcl_bd_detail_compare DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS compare IMPORTING it_selected TYPE zif_bd_types=>ty_roles
                                    it_roles TYPE zif_bd_types=>ty_roles
                                    it_links TYPE zif_bd_types=>ty_memberships
                                    it_assignments TYPE zif_bd_types=>ty_assignments
                                    iv_date TYPE d
                          RETURNING VALUE(rt_rows) TYPE zcl_bd_role_detail=>ty_rows.
  PRIVATE SECTION.
    TYPES ty_index TYPE SORTED TABLE OF zcl_bd_role_detail=>ty_row
      WITH UNIQUE KEY category related_role user_name origin valid_from valid_to.
    CLASS-METHODS annotate IMPORTING it_source TYPE zcl_bd_role_detail=>ty_rows
                                     it_other TYPE ty_index
                                     iv_side TYPE c
                           CHANGING ct_result TYPE zcl_bd_role_detail=>ty_rows.
ENDCLASS.

CLASS zcl_bd_detail_compare IMPLEMENTATION.
  METHOD compare.
    DATA(lt_combined) = zcl_bd_role_detail=>build_pair(
      it_selected = it_selected it_roles = it_roles it_links = it_links
      it_assignments = it_assignments iv_date = iv_date ).
    IF lt_combined IS INITIAL.
      RETURN.
    ENDIF.
    DATA(ls_first) = it_selected[ 1 ].
    DATA lt_left TYPE zcl_bd_role_detail=>ty_rows.
    DATA lt_right TYPE zcl_bd_role_detail=>ty_rows.
    DATA lt_left_index TYPE ty_index.
    DATA lt_right_index TYPE ty_index.
    LOOP AT lt_combined INTO DATA(ls_row).
      IF ls_row-system_id = ls_first-system_id AND ls_row-client_id = ls_first-client_id
         AND ls_row-role_name = ls_first-role_name.
        INSERT ls_row INTO TABLE lt_left_index.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
        APPEND ls_row TO lt_left.
      ELSE.
        INSERT ls_row INTO TABLE lt_right_index.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
        APPEND ls_row TO lt_right.
      ENDIF.
    ENDLOOP.
    IF lt_left IS INITIAL OR lt_right IS INITIAL.
      RETURN.
    ENDIF.
    annotate( EXPORTING it_source = lt_left it_other = lt_right_index iv_side = 'L'
              CHANGING ct_result = rt_rows ).
    annotate( EXPORTING it_source = lt_right it_other = lt_left_index iv_side = 'R'
              CHANGING ct_result = rt_rows ).
  ENDMETHOD.

  METHOD annotate.
    LOOP AT it_source INTO DATA(ls_row).
      IF iv_side = 'L'.
        ls_row-compare_side = 'LEFT'.
        ls_row-difference = 'LEFT_ONLY'.
      ELSE.
        ls_row-compare_side = 'RIGHT'.
        ls_row-difference = 'RIGHT_ONLY'.
      ENDIF.
      READ TABLE it_other INTO DATA(ls_other) WITH TABLE KEY
        category = ls_row-category related_role = ls_row-related_role
        user_name = ls_row-user_name origin = ls_row-origin
        valid_from = ls_row-valid_from valid_to = ls_row-valid_to.
      IF sy-subrc = 0.
        IF ls_other-status = ls_row-status AND
           ( ls_row-category <> 'ROLE' OR ls_other-role_kind = ls_row-role_kind ).
          ls_row-difference = 'MATCH'.
        ELSE.
          ls_row-difference = 'DIFFERENT'.
        ENDIF.
      ENDIF.
      APPEND ls_row TO ct_result.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
