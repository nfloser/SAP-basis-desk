CLASS zcl_bd_navigation DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES ty_key TYPE zcl_bd_role_workspace=>ty_key.
    TYPES ty_keys TYPE STANDARD TABLE OF ty_key WITH EMPTY KEY.
    CONSTANTS c_history_limit TYPE i VALUE 100.
    CONSTANTS c_favorite_limit TYPE i VALUE 10.
    METHODS constructor IMPORTING it_nodes TYPE ty_keys it_roles TYPE ty_keys.
    METHODS record IMPORTING iv_key TYPE ty_key
                   RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS candidate IMPORTING iv_delta TYPE i RETURNING VALUE(rv_key) TYPE ty_key.
    METHODS move IMPORTING iv_delta TYPE i iv_key TYPE ty_key
                 RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS current RETURNING VALUE(rv_key) TYPE ty_key.
    METHODS toggle_favorite IMPORTING iv_key TYPE ty_key
                            RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS favorites RETURNING VALUE(rt_keys) TYPE ty_keys.
  PRIVATE SECTION.
    DATA mt_nodes TYPE SORTED TABLE OF ty_key WITH UNIQUE KEY table_line.
    DATA mt_roles TYPE SORTED TABLE OF ty_key WITH UNIQUE KEY table_line.
    DATA mt_history TYPE ty_keys.
    DATA mv_pos TYPE i.
    DATA mt_favorites TYPE ty_keys.
ENDCLASS.

CLASS zcl_bd_navigation IMPLEMENTATION.
  METHOD constructor.
    LOOP AT it_nodes INTO DATA(lv_key).
      IF lv_key IS NOT INITIAL.
        INSERT lv_key INTO TABLE mt_nodes.
      ENDIF.
    ENDLOOP.
    LOOP AT it_roles INTO lv_key.
      READ TABLE mt_nodes TRANSPORTING NO FIELDS WITH TABLE KEY table_line = lv_key.
      IF sy-subrc = 0 AND lv_key CP 'R:*'.
        INSERT lv_key INTO TABLE mt_roles.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD record.
    READ TABLE mt_nodes TRANSPORTING NO FIELDS WITH TABLE KEY table_line = iv_key.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF current( ) = iv_key.
      rv_ok = abap_true.
      RETURN.
    ENDIF.
    DATA lv_next TYPE i.
    lv_next = mv_pos + 1.
    IF lv_next <= lines( mt_history ).
      DELETE mt_history FROM lv_next.
    ENDIF.
    APPEND iv_key TO mt_history.
    IF lines( mt_history ) > c_history_limit.
      DELETE mt_history INDEX 1.
    ENDIF.
    mv_pos = lines( mt_history ).
    rv_ok = abap_true.
  ENDMETHOD.

  METHOD candidate.
    IF iv_delta <> -1 AND iv_delta <> 1.
      RETURN.
    ENDIF.
    DATA(lv_next) = mv_pos + iv_delta.
    IF lv_next < 1 OR lv_next > lines( mt_history ).
      RETURN.
    ENDIF.
    READ TABLE mt_history INDEX lv_next INTO rv_key.
  ENDMETHOD.

  METHOD move.
    DATA(lv_candidate) = candidate( iv_delta ).
    IF lv_candidate IS INITIAL OR lv_candidate <> iv_key.
      RETURN.
    ENDIF.
    mv_pos = mv_pos + iv_delta.
    rv_ok = abap_true.
  ENDMETHOD.

  METHOD current.
    IF mv_pos > 0.
      READ TABLE mt_history INDEX mv_pos INTO rv_key.
    ENDIF.
  ENDMETHOD.

  METHOD toggle_favorite.
    READ TABLE mt_roles TRANSPORTING NO FIELDS WITH TABLE KEY table_line = iv_key.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    DELETE mt_favorites WHERE table_line = iv_key.
    IF sy-subrc = 0.
      rv_ok = abap_true.
      RETURN.
    ENDIF.
    IF lines( mt_favorites ) >= c_favorite_limit.
      RETURN.
    ENDIF.
    APPEND iv_key TO mt_favorites.
    rv_ok = abap_true.
  ENDMETHOD.

  METHOD favorites.
    rt_keys = mt_favorites.
  ENDMETHOD.
ENDCLASS.
