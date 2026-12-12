REPORT zbd_local_ddic_check.

TYPES: BEGIN OF ty_requirement,
         ddic_name TYPE string,
         fields    TYPE string,
       END OF ty_requirement,
       ty_requirements TYPE STANDARD TABLE OF ty_requirement WITH EMPTY KEY.

START-OF-SELECTION.
  DATA(lt_requirements) = VALUE ty_requirements(
    ( ddic_name = 'AGR_DEFINE' fields = 'MANDT AGR_NAME' )
    ( ddic_name = 'AGR_FLAGS'  fields = 'MANDT AGR_NAME FLAG_TYPE FLAG_VALUE' )
    ( ddic_name = 'AGR_AGRS'   fields = 'MANDT AGR_NAME CHILD_AGR' )
    ( ddic_name = 'AGR_USERS'  fields = 'MANDT AGR_NAME UNAME FROM_DAT TO_DAT COL_FLAG ORG_FLAG EXCLUDE' )
    ( ddic_name = 'USR02'      fields = 'MANDT BNAME CLASS' )
    ( ddic_name = 'DD25V'      fields = 'VIEWNAME' ) ).
  DATA lt_required_fields TYPE STANDARD TABLE OF string WITH EMPTY KEY.
  DATA lv_findings TYPE i.

  WRITE / 'BasisDesk local reader: active DDIC metadata'.
  ULINE.
  LOOP AT lt_requirements INTO DATA(ls_requirement).
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    CLEAR lo_type.
    cl_abap_typedescr=>describe_by_name(
      EXPORTING p_name = ls_requirement-ddic_name
      RECEIVING p_descr_ref = lo_type
      EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0 OR lo_type IS NOT BOUND.
      WRITE: / ls_requirement-ddic_name, 18 'Type unavailable'.
      lv_findings = lv_findings + 1.
      CONTINUE.
    ENDIF.

    IF lo_type->kind <> cl_abap_typedescr=>kind_struct.
      WRITE: / ls_requirement-ddic_name, 18 'Expected a structured type'.
      lv_findings = lv_findings + 1.
      CONTINUE.
    ENDIF.

    DATA(lo_structure) = CAST cl_abap_structdescr( lo_type ).
    DATA lt_fields TYPE ddfields.
    CLEAR lt_fields.
    lo_structure->get_ddic_field_list(
      RECEIVING p_field_list = lt_fields
      EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0 OR lt_fields IS INITIAL.
      WRITE: / ls_requirement-ddic_name, 18 'DDIC field list unavailable'.
      lv_findings = lv_findings + 1.
      CONTINUE.
    ENDIF.

    SPLIT ls_requirement-fields AT space INTO TABLE lt_required_fields.
    DATA(lv_before) = lv_findings.
    LOOP AT lt_required_fields INTO DATA(lv_field).
      READ TABLE lt_fields TRANSPORTING NO FIELDS WITH KEY fieldname = lv_field.
      IF sy-subrc <> 0.
        WRITE: / ls_requirement-ddic_name, 18 'Missing field:', lv_field.
        lv_findings = lv_findings + 1.
      ENDIF.
    ENDLOOP.
    IF lv_findings = lv_before.
      WRITE: / ls_requirement-ddic_name, 18 'Required fields found'.
    ENDIF.
  ENDLOOP.

  ULINE.
  WRITE: / 'Metadata findings:', lv_findings.
  WRITE / 'Reader activation and authorization checks still require native acceptance.'.
