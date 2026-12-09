CLASS ltc_transport_double DEFINITION FINAL.
  PUBLIC SECTION.
    INTERFACES zif_bd_remote_transport.
    DATA reply TYPE zif_bd_remote_transport=>ty_reply.
    DATA calls TYPE i.
    DATA route TYPE zif_bd_remote_transport=>ty_route_name.
    DATA query TYPE zif_bd_role_reader=>ty_query.
ENDCLASS.
CLASS ltc_transport_double IMPLEMENTATION.
  METHOD zif_bd_remote_transport~exchange.
    calls = calls + 1.
    route = iv_route.
    query = is_query.
    rs_reply = reply.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_remote_router DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mo_transport TYPE REF TO ltc_transport_double.
    DATA mo_router TYPE REF TO zcl_bd_remote_router.
    DATA ms_query TYPE zif_bd_role_reader=>ty_query.
    DATA mt_routes TYPE zcl_bd_remote_router=>ty_routes.
    METHODS setup.
    METHODS exact_route FOR TESTING.
    METHODS second_client FOR TESTING.
    METHODS unknown_scope FOR TESTING.
    METHODS malformed_query FOR TESTING.
    METHODS duplicate_scope FOR TESTING.
    METHODS duplicate_route FOR TESTING.
    METHODS reserved_route FOR TESTING.
    METHODS invalid_route FOR TESTING.
    METHODS empty_config FOR TESTING.
    METHODS no_transport FOR TESTING.
    METHODS config_copy FOR TESTING.
    METHODS peer_mismatch FOR TESTING.
    METHODS protocol_mismatch FOR TESTING.
    METHODS response_mismatch FOR TESTING.
    METHODS foreign_row FOR TESTING.
    METHODS denied FOR TESTING.
    METHODS empty FOR TESTING.
    METHODS unavailable FOR TESTING.
    METHODS unavailable_with_data FOR TESTING.
    METHODS unknown_transport FOR TESTING.
    METHODS unknown_status FOR TESTING.
    METHODS denied_with_data FOR TESTING.
    METHODS zero_client FOR TESTING.
    METHODS read RETURNING VALUE(rs_result) TYPE zif_bd_role_reader=>ty_result.
    METHODS rebuild.
ENDCLASS.

CLASS ltc_remote_router IMPLEMENTATION.
  METHOD setup.
    mo_transport = NEW ltc_transport_double( ).
    ms_query = VALUE #( system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER' ).
    mt_routes = VALUE #( ( system_id = 'DEV' client_id = '100' route_name = 'DEMO_DEV_100' )
                         ( system_id = 'DEV' client_id = '200' route_name = 'DEMO_DEV_200' ) ).
    mo_transport->reply = VALUE #( transport_state = 'RECEIVED' protocol = 1
      peer_system = 'DEV' peer_client = '100' result = VALUE #( query = ms_query status = 'FOUND'
        roles = VALUE #( ( system_id = 'DEV' client_id = '100'
          role_name = 'DEMO_READER' role_kind = 'SINGLE' ) ) ) ).
    rebuild( ).
  ENDMETHOD.
  METHOD rebuild.
    mo_router = NEW zcl_bd_remote_router( it_routes = mt_routes io_transport = mo_transport ).
  ENDMETHOD.
  METHOD read.
    rs_result = mo_router->zif_bd_role_reader~read_role( ms_query ).
  ENDMETHOD.
  METHOD exact_route.
    cl_abap_unit_assert=>assert_equals( act = read( ) exp = mo_transport->reply-result ).
    cl_abap_unit_assert=>assert_equals( act = mo_transport->route exp = 'DEMO_DEV_100' ).
    cl_abap_unit_assert=>assert_equals( act = mo_transport->query exp = ms_query ).
    cl_abap_unit_assert=>assert_equals( act = mo_transport->calls exp = 1 ).
  ENDMETHOD.
  METHOD second_client.
    ms_query-client_id = '200'.
    mo_transport->reply-peer_client = '200'.
    mo_transport->reply-result-query = ms_query.
    mo_transport->reply-result-roles[ 1 ]-client_id = '200'.
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'FOUND' ).
    cl_abap_unit_assert=>assert_equals( act = mo_transport->route exp = 'DEMO_DEV_200' ).
  ENDMETHOD.
  METHOD unknown_scope.
    ms_query-client_id = '999'.
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'UNAVAILABLE' ).
    cl_abap_unit_assert=>assert_initial( mo_transport->calls ).
  ENDMETHOD.
  METHOD malformed_query.
    ms_query-client_id = 'ABC'.
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
    cl_abap_unit_assert=>assert_initial( mo_transport->calls ).
  ENDMETHOD.
  METHOD duplicate_scope.
    APPEND VALUE #( system_id = 'DEV' client_id = '100' route_name = 'OTHER' ) TO mt_routes.
    rebuild( ).
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( mo_transport->calls ).
  ENDMETHOD.
  METHOD duplicate_route.
    mt_routes[ 2 ]-route_name = mt_routes[ 1 ]-route_name.
    rebuild( ).
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( mo_transport->calls ).
  ENDMETHOD.
  METHOD reserved_route.
    mt_routes[ 2 ]-route_name = 'NONE'.
    rebuild( ).
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( mo_transport->calls ).
  ENDMETHOD.
  METHOD invalid_route.
    mt_routes[ 2 ]-route_name = 'DEMO*'.
    rebuild( ).
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( mo_transport->calls ).
  ENDMETHOD.
  METHOD empty_config.
    CLEAR mt_routes.
    rebuild( ).
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'UNAVAILABLE' ).
    cl_abap_unit_assert=>assert_initial( mo_transport->calls ).
  ENDMETHOD.
  METHOD no_transport.
    CLEAR mo_transport.
    rebuild( ).
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
  ENDMETHOD.
  METHOD config_copy.
    CLEAR mt_routes.
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'FOUND' ).
    cl_abap_unit_assert=>assert_equals( act = mo_transport->route exp = 'DEMO_DEV_100' ).
  ENDMETHOD.
  METHOD peer_mismatch.
    mo_transport->reply-peer_client = '200'.
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
    cl_abap_unit_assert=>assert_equals( act = mo_transport->calls exp = 1 ).
    mo_transport->reply-peer_client = '100'.
    mo_transport->reply-peer_system = 'QAS'.
    ls_result = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD protocol_mismatch.
    mo_transport->reply-protocol = 2.
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD response_mismatch.
    mo_transport->reply-result-query-role_name = 'OTHER'.
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-query exp = ms_query ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD foreign_row.
    mo_transport->reply-result-roles[ 1 ]-client_id = '200'.
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD denied.
    CLEAR mo_transport->reply-result-roles.
    mo_transport->reply-result-status = 'DENIED'.
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'DENIED' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
    cl_abap_unit_assert=>assert_equals( act = mo_transport->calls exp = 1 ).
  ENDMETHOD.
  METHOD empty.
    CLEAR mo_transport->reply-result-roles.
    mo_transport->reply-result-status = 'EMPTY'.
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'EMPTY' ).
  ENDMETHOD.
  METHOD unavailable.
    mo_transport->reply = VALUE #( transport_state = 'UNAVAILABLE' ).
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'UNAVAILABLE' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
    cl_abap_unit_assert=>assert_equals( act = mo_transport->calls exp = 1 ).
  ENDMETHOD.
  METHOD unavailable_with_data.
    mo_transport->reply-transport_state = 'UNAVAILABLE'.
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD unknown_transport.
    mo_transport->reply-transport_state = 'UNKNOWN'.
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
  ENDMETHOD.
  METHOD unknown_status.
    mo_transport->reply-result-status = 'UNKNOWN'.
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD denied_with_data.
    mo_transport->reply-result-status = 'DENIED'.
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD zero_client.
    mt_routes[ 1 ]-client_id = '000'.
    rebuild( ).
    ms_query-client_id = '000'.
    mo_transport->reply-peer_client = '000'.
    mo_transport->reply-result-query = ms_query.
    mo_transport->reply-result-roles[ 1 ]-client_id = '000'.
    DATA(ls_result) = read( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'FOUND' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-roles[ 1 ]-client_id exp = '000' ).
  ENDMETHOD.
ENDCLASS.
