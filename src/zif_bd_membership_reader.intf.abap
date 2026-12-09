INTERFACE zif_bd_membership_reader PUBLIC.
  CONSTANTS c_members TYPE c LENGTH 1 VALUE 'M'.
  CONSTANTS c_usage TYPE c LENGTH 1 VALUE 'U'.
  TYPES: BEGIN OF ty_query,
           anchor TYPE zif_bd_role_reader=>ty_query,
           direction TYPE c LENGTH 1,
         END OF ty_query,
         BEGIN OF ty_result,
           query TYPE ty_query,
           status TYPE zif_bd_role_reader=>ty_status,
           links TYPE zif_bd_types=>ty_memberships,
         END OF ty_result.
  METHODS read_links IMPORTING is_query TYPE ty_query
                     RETURNING VALUE(rs_result) TYPE ty_result.
ENDINTERFACE.
