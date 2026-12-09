CLASS zcl_bd_assignments DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_row,
             system_id TYPE zif_bd_types=>ty_role-system_id,
             client_id TYPE zif_bd_types=>ty_role-client_id,
             user_name TYPE zif_bd_types=>ty_assignment-user_name,
             role_name TYPE zif_bd_types=>ty_role-role_name,
             valid_from TYPE d,
             valid_to TYPE d,
             origin TYPE zif_bd_types=>ty_assignment-origin,
             validity TYPE c LENGTH 12,
             role_status TYPE c LENGTH 12,
           END OF ty_row,
           ty_rows TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.
    CLASS-METHODS valid_date IMPORTING iv_date TYPE d
                             RETURNING VALUE(rv_valid) TYPE abap_bool.
    CLASS-METHODS find IMPORTING it_roles TYPE zif_bd_types=>ty_roles
                                 it_assignments TYPE zif_bd_types=>ty_assignments
                                 iv_as_of TYPE d
                                 iv_user TYPE zif_bd_types=>ty_assignment-user_name OPTIONAL
                                 iv_role TYPE zif_bd_types=>ty_role-role_name OPTIONAL
                                 iv_system TYPE zif_bd_types=>ty_role-system_id OPTIONAL
                                 iv_client TYPE zif_bd_types=>ty_role-client_id OPTIONAL
                       RETURNING VALUE(rt_rows) TYPE ty_rows.
ENDCLASS.

CLASS zcl_bd_assignments IMPLEMENTATION.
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
