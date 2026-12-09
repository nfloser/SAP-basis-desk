INTERFACE zif_bd_inventory PUBLIC.
  METHODS list_roles RETURNING VALUE(rt_roles) TYPE zif_bd_types=>ty_roles.
  METHODS list_memberships RETURNING VALUE(rt_links) TYPE zif_bd_types=>ty_memberships.
  METHODS list_assignments RETURNING VALUE(rt_assignments) TYPE zif_bd_types=>ty_assignments.
  METHODS list_requests RETURNING VALUE(rt_requests) TYPE zif_bd_types=>ty_requests.
  METHODS list_cts_objects RETURNING VALUE(rt_objects) TYPE zif_bd_types=>ty_cts_objects.
  METHODS list_imports RETURNING VALUE(rt_imports) TYPE zif_bd_types=>ty_imports.
ENDINTERFACE.
