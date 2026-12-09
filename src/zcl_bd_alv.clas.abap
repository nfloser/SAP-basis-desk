CLASS zcl_bd_alv DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS show IMPORTING iv_title TYPE lvc_title
                                 iv_optimize TYPE abap_bool DEFAULT abap_false
                       CHANGING ct_table TYPE STANDARD TABLE.
ENDCLASS.

CLASS zcl_bd_alv IMPLEMENTATION.

  METHOD show.
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_alv)
                                CHANGING t_table = ct_table ).
        lo_alv->get_display_settings( )->set_list_header( iv_title ).
        lo_alv->get_functions( )->set_all( abap_true ).
        IF iv_optimize = abap_true.
          lo_alv->get_columns( )->set_optimize( abap_true ).
        ENDIF.
        lo_alv->display( ).
      CATCH cx_salv_msg INTO DATA(lx_error).
        MESSAGE lx_error->get_text( ) TYPE 'E'.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
