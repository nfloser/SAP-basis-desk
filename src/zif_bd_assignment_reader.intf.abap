INTERFACE zif_bd_assignment_reader PUBLIC.
  TYPES: BEGIN OF ty_query,
           anchor TYPE zif_bd_role_reader=>ty_query,
           user_name TYPE zif_bd_types=>ty_assignment-user_name,
           key_date TYPE d,
         END OF ty_query,
         BEGIN OF ty_row,
           system_id TYPE zif_bd_types=>ty_role-system_id,
           client_id TYPE zif_bd_types=>ty_role-client_id,
           role_name TYPE zif_bd_types=>ty_role-role_name,
           user_name TYPE zif_bd_types=>ty_assignment-user_name,
           valid_from TYPE d,
           valid_to TYPE d,
           col_flag TYPE c LENGTH 1,
           org_flag TYPE c LENGTH 1,
           exclude_flag TYPE c LENGTH 1,
           validity TYPE c LENGTH 12,
         END OF ty_row,
         ty_rows TYPE SORTED TABLE OF ty_row
           WITH UNIQUE KEY system_id client_id role_name user_name valid_from valid_to,
         BEGIN OF ty_result,
           query TYPE ty_query,
           status TYPE zif_bd_role_reader=>ty_status,
           rows TYPE ty_rows,
         END OF ty_result.
  METHODS read_assignments IMPORTING is_query TYPE ty_query
                           RETURNING VALUE(rs_result) TYPE ty_result.
ENDINTERFACE.
