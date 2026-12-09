INTERFACE zif_bd_role_reader PUBLIC.
  TYPES ty_status TYPE c LENGTH 12.
  CONSTANTS c_found TYPE ty_status VALUE 'FOUND'.
  CONSTANTS c_empty TYPE ty_status VALUE 'EMPTY'.
  CONSTANTS c_denied TYPE ty_status VALUE 'DENIED'.
  CONSTANTS c_unavailable TYPE ty_status VALUE 'UNAVAILABLE'.
  CONSTANTS c_invalid TYPE ty_status VALUE 'INVALID'.
  CONSTANTS c_error TYPE ty_status VALUE 'ERROR'.

  TYPES: BEGIN OF ty_query,
           system_id TYPE zif_bd_types=>ty_role-system_id,
           client_id TYPE c LENGTH 3,
           role_name TYPE zif_bd_types=>ty_role-role_name,
         END OF ty_query,
         BEGIN OF ty_result,
           query TYPE ty_query,
           status TYPE ty_status,
           roles TYPE zif_bd_types=>ty_roles,
         END OF ty_result.

  METHODS read_role IMPORTING is_query TYPE ty_query
                    RETURNING VALUE(rs_result) TYPE ty_result.
ENDINTERFACE.
