CLASS zcl_bd_demo_provider DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_bd_inventory.
ENDCLASS.

CLASS zcl_bd_demo_provider IMPLEMENTATION.
  METHOD zif_bd_inventory~list_roles.
    rt_roles = VALUE #(
      ( system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'DEV' client_id = '200' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'DEV' client_id = '100' role_name = 'DEMO_TEAM' role_kind = 'COMPOSITE' )
      ( system_id = 'QAS' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'QAS' client_id = '100' role_name = 'DEMO_REVIEW' role_kind = 'COMPOSITE' ) ).
  ENDMETHOD.
  METHOD zif_bd_inventory~list_memberships.
    rt_links = VALUE #(
      ( system_id = 'DEV' client_id = '100' composite_name = 'DEMO_TEAM' member_name = 'DEMO_READER' )
      ( system_id = 'QAS' client_id = '100' composite_name = 'DEMO_REVIEW' member_name = 'DEMO_READER' ) ).
  ENDMETHOD.
  METHOD zif_bd_inventory~list_assignments.
    rt_assignments = VALUE #(
      ( system_id = 'DEV' client_id = '100' user_name = 'DEMO_USER01'
        role_name = 'DEMO_READER' valid_from = '20250101' valid_to = '99991231' origin = 'DIRECT' )
      ( system_id = 'DEV' client_id = '100' user_name = 'DEMO_USER02'
        role_name = 'DEMO_TEAM' valid_from = '20250101' valid_to = '99991231' origin = 'DIRECT' )
      ( system_id = 'DEV' client_id = '100' user_name = 'DEMO_USER02'
        role_name = 'DEMO_READER' valid_from = '20250101' valid_to = '99991231' origin = 'COMPOSITE' )
      ( system_id = 'DEV' client_id = '200' user_name = 'DEMO_USER01'
        role_name = 'DEMO_READER' valid_from = '20200101' valid_to = '20241231' origin = 'DIRECT' )
      ( system_id = 'QAS' client_id = '100' user_name = 'DEMO_USER01'
        role_name = 'DEMO_READER' valid_from = '20250101' valid_to = '99991231' origin = 'DIRECT' ) ).
  ENDMETHOD.
  METHOD zif_bd_inventory~list_requests.
    rt_requests = VALUE #(
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900001'
        purpose = 'CREATE' release_status = 'RELEASED' )
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900002'
        purpose = 'DELETE' release_status = 'RELEASED' predecessor = 'DEVK900001' )
      ( system_id = 'DEV' client_id = '200' request_id = 'DEVK900003'
        purpose = 'CREATE' release_status = 'OPEN' ) ).
  ENDMETHOD.
  METHOD zif_bd_inventory~list_cts_objects.
    rt_objects = VALUE #(
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900001'
        role_name = 'DEMO_NEW' object_kind = 'SINGLE' intention = 'UPSERT' )
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900001'
        role_name = 'DEMO_TEAM' object_kind = 'COMPOSITE' intention = 'UPSERT' )
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900002'
        role_name = 'DEMO_READER' object_kind = 'SINGLE' intention = 'DELETE' )
      ( system_id = 'DEV' client_id = '200' request_id = 'DEVK900003'
        role_name = 'DEMO_OTHER' object_kind = 'SINGLE' intention = 'UPSERT' ) ).
  ENDMETHOD.
  METHOD zif_bd_inventory~list_imports.
    rt_imports = VALUE #(
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900001'
        target_system = 'QAS' target_client = '100' route_pos = 1 import_status = 'IMPORTED' )
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900001'
        target_system = 'PRD' target_client = '100' route_pos = 2 import_status = 'PENDING' )
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900002'
        target_system = 'QAS' target_client = '100' route_pos = 1 import_status = 'PENDING' )
      ( system_id = 'DEV' client_id = '100' request_id = 'DEVK900002'
        target_system = 'PRD' target_client = '100' route_pos = 2 import_status = 'PENDING' ) ).
  ENDMETHOD.
ENDCLASS.
