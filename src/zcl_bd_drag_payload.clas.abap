CLASS zcl_bd_drag_payload DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    DATA owner TYPE REF TO object READ-ONLY.
    DATA entry TYPE zcl_bd_role_workspace=>ty_entry READ-ONLY.
    METHODS constructor IMPORTING io_owner TYPE REF TO object
                                  is_entry TYPE zcl_bd_role_workspace=>ty_entry.
ENDCLASS.
CLASS zcl_bd_drag_payload IMPLEMENTATION.
  METHOD constructor.
    owner = io_owner.
    entry = is_entry.
  ENDMETHOD.
ENDCLASS.
