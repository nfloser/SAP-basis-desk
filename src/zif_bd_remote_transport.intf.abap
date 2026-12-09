INTERFACE zif_bd_remote_transport PUBLIC.
  TYPES ty_route_name TYPE c LENGTH 32.
  TYPES ty_transport_state TYPE c LENGTH 12.
  CONSTANTS c_protocol TYPE i VALUE 1.
  CONSTANTS c_received TYPE ty_transport_state VALUE 'RECEIVED'.
  CONSTANTS c_unavailable TYPE ty_transport_state VALUE 'UNAVAILABLE'.
  CONSTANTS c_error TYPE ty_transport_state VALUE 'ERROR'.
  TYPES: BEGIN OF ty_reply,
           transport_state TYPE ty_transport_state,
           protocol TYPE i,
           peer_system TYPE zif_bd_role_reader=>ty_query-system_id,
           peer_client TYPE zif_bd_role_reader=>ty_query-client_id,
           result TYPE zif_bd_role_reader=>ty_result,
         END OF ty_reply.
  METHODS exchange IMPORTING iv_route TYPE ty_route_name
                             is_query TYPE zif_bd_role_reader=>ty_query
                   RETURNING VALUE(rs_reply) TYPE ty_reply.
ENDINTERFACE.
