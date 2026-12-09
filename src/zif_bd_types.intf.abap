INTERFACE zif_bd_types PUBLIC.
  TYPES: BEGIN OF ty_role,
           system_id TYPE c LENGTH 3,
           client_id TYPE n LENGTH 3,
           role_name TYPE c LENGTH 30,
           role_kind TYPE c LENGTH 12,
         END OF ty_role,
         ty_roles TYPE STANDARD TABLE OF ty_role WITH EMPTY KEY.

  TYPES: BEGIN OF ty_membership,
           system_id TYPE ty_role-system_id,
           client_id TYPE ty_role-client_id,
           composite_name TYPE ty_role-role_name,
           member_name TYPE ty_role-role_name,
         END OF ty_membership,
         ty_memberships TYPE SORTED TABLE OF ty_membership
           WITH UNIQUE KEY system_id client_id composite_name member_name.

  TYPES: BEGIN OF ty_assignment,
           system_id TYPE ty_role-system_id,
           client_id TYPE ty_role-client_id,
           user_name TYPE c LENGTH 12,
           role_name TYPE ty_role-role_name,
           valid_from TYPE d,
           valid_to TYPE d,
           origin TYPE c LENGTH 12,
         END OF ty_assignment,
         ty_assignments TYPE SORTED TABLE OF ty_assignment WITH UNIQUE KEY
           system_id client_id user_name role_name valid_from valid_to origin.

  TYPES: BEGIN OF ty_request,
           system_id TYPE ty_role-system_id,
           client_id TYPE ty_role-client_id,
           request_id TYPE c LENGTH 10,
           purpose TYPE c LENGTH 8,
           release_status TYPE c LENGTH 10,
           predecessor TYPE c LENGTH 10,
         END OF ty_request,
         ty_requests TYPE SORTED TABLE OF ty_request
           WITH UNIQUE KEY system_id client_id request_id.

  TYPES: BEGIN OF ty_cts_object,
           system_id TYPE ty_role-system_id,
           client_id TYPE ty_role-client_id,
           request_id TYPE ty_request-request_id,
           role_name TYPE ty_role-role_name,
           object_kind TYPE ty_role-role_kind,
           intention TYPE c LENGTH 8,
         END OF ty_cts_object,
         ty_cts_objects TYPE SORTED TABLE OF ty_cts_object
           WITH UNIQUE KEY system_id client_id request_id role_name.

  TYPES: BEGIN OF ty_import,
           system_id TYPE ty_role-system_id,
           client_id TYPE ty_role-client_id,
           request_id TYPE ty_request-request_id,
           target_system TYPE ty_role-system_id,
           target_client TYPE ty_role-client_id,
           route_pos TYPE i,
           import_status TYPE c LENGTH 10,
         END OF ty_import,
         ty_imports TYPE SORTED TABLE OF ty_import
           WITH UNIQUE KEY system_id client_id request_id target_system target_client.
ENDINTERFACE.
