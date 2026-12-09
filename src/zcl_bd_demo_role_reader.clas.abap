CLASS zcl_bd_demo_role_reader DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_bd_role_reader.
    METHODS constructor IMPORTING io_inventory TYPE REF TO zif_bd_inventory.
  PRIVATE SECTION.
    DATA mo_inventory TYPE REF TO zif_bd_inventory.
ENDCLASS.

CLASS zcl_bd_demo_role_reader IMPLEMENTATION.
  METHOD constructor.
    mo_inventory = io_inventory.
  ENDMETHOD.

  METHOD zif_bd_role_reader~read_role.
    rs_result-query = is_query.
    rs_result-status = zif_bd_role_reader=>c_invalid.
    IF zcl_bd_scoped_read=>valid_query( is_query ) = abap_false.
      RETURN.
    ENDIF.
    rs_result-status = zif_bd_role_reader=>c_error.
    IF mo_inventory IS NOT BOUND.
      RETURN.
    ENDIF.

    " Explicit synthetic scope catalogue; availability is not inferred from role rows.
    IF NOT ( ( is_query-system_id = 'DEV' AND
               ( is_query-client_id = '100' OR is_query-client_id = '200' ) )
             OR ( is_query-system_id = 'QAS' AND is_query-client_id = '100' ) ).
      rs_result-status = zif_bd_role_reader=>c_unavailable.
      RETURN.
    ENDIF.
    DATA(lo_search) = NEW zcl_bd_role_search( mo_inventory ).
    rs_result-roles = lo_search->find(
      iv_system = is_query-system_id iv_client = CONV #( is_query-client_id )
      iv_role = is_query-role_name ).
    IF rs_result-roles IS INITIAL.
      rs_result-status = zif_bd_role_reader=>c_empty.
    ELSE.
      rs_result-status = zif_bd_role_reader=>c_found.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
