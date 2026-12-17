prompt --application/pages/page_00030
begin
--   Manifest
--     PAGE: 00030
--   Manifest End
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2026.04.07'
,p_release=>'26.2.2'
,p_default_workspace_id=>8557037856432863
,p_default_application_id=>100
,p_default_id_offset=>0
,p_default_owner=>'VOIDWATCH_GAME'
);
wwv_flow_imp_page.create_page(
 p_id=>30
,p_name=>'Armory'
,p_alias=>'ARMORY'
,p_step_title=>'Armory'
,p_autocomplete_on_off=>'OFF'
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_help_text=>'Knight weapons, equipment, Orders and munitions, with who may take them.'
,p_page_component_map=>'18'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000030001)
,p_plug_name=>'Armory'
,p_static_id=>'armory'
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>2103954283454391425
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_query_type=>'SQL'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select item_id,',
'       initcap(item_type) item_type,',
'       display_name name,',
'       initcap(nvl(slot_code, ability_kind)) slot,',
'       traits_html traits,',
'       rules_text,',
'       munition_types,',
'       allowed_classes,',
'       required_armor',
'  from vw_item_v',
' where faction_code = ''VOIDWATCH''',
'   and item_type <> ''ARMOR''',
'   and status = ''ACTIVE'''))
,p_plug_source_type=>'NATIVE_IR'
,p_ai_enabled=>false
);
wwv_flow_imp_page.create_worksheet(
 p_id=>wwv_flow_imp.id(71000000030002)
,p_max_row_count_message=>'The maximum row count for this report is #MAX_ROW_COUNT# rows.  Please apply a filter to reduce the number of records in your query.'
,p_no_data_found_message=>'No data found.'
,p_pagination_type=>'ROWS_X_TO_Y'
,p_pagination_display_pos=>'BOTTOM_RIGHT'
,p_report_list_mode=>'TABS'
,p_lazy_loading=>false
,p_show_detail_link=>'N'
,p_download_formats=>'CSV:HTML:XLSX:PDF'
,p_enable_mail_download=>'Y'
,p_internal_uid=>71000000030002
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000030011)
,p_db_column_name=>'ALLOWED_CLASSES'
,p_display_order=>8
,p_column_identifier=>'H'
,p_column_label=>'Classes'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000030004)
,p_db_column_name=>'ITEM_ID'
,p_display_order=>1
,p_column_identifier=>'A'
,p_column_label=>'Id'
,p_column_type=>'NUMBER'
,p_display_text_as=>'HIDDEN_ESCAPE_SC'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000030006)
,p_db_column_name=>'ITEM_TYPE'
,p_display_order=>3
,p_column_identifier=>'C'
,p_column_label=>'Type'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000030010)
,p_db_column_name=>'MUNITION_TYPES'
,p_display_order=>7
,p_column_identifier=>'G'
,p_column_label=>'Munition Type'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000030005)
,p_db_column_name=>'NAME'
,p_display_order=>2
,p_column_identifier=>'B'
,p_column_label=>'Name'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000030012)
,p_db_column_name=>'REQUIRED_ARMOR'
,p_display_order=>9
,p_column_identifier=>'I'
,p_column_label=>'Armor'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000030009)
,p_db_column_name=>'RULES_TEXT'
,p_display_order=>6
,p_column_identifier=>'F'
,p_column_label=>'Rules'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000030007)
,p_db_column_name=>'SLOT'
,p_display_order=>4
,p_column_identifier=>'D'
,p_column_label=>'Slot / Kind'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000030008)
,p_db_column_name=>'TRAITS'
,p_display_order=>5
,p_column_identifier=>'E'
,p_column_label=>'Traits'
,p_column_type=>'STRING'
,p_display_text_as=>'WITHOUT_MODIFICATION'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_rpt(
 p_id=>wwv_flow_imp.id(71000000030003)
,p_application_user=>'APXWS_DEFAULT'
,p_report_seq=>10
,p_report_alias=>'71000000030002'
,p_status=>'PUBLIC'
,p_is_default=>'Y'
,p_report_columns=>'NAME:ITEM_TYPE:SLOT:TRAITS:RULES_TEXT:MUNITION_TYPES:ALLOWED_CLASSES:REQUIRED_ARMOR'
,p_sort_column_1=>'ITEM_TYPE'
,p_sort_direction_1=>'ASC'
,p_sort_column_2=>'SLOT'
,p_sort_direction_2=>'ASC'
,p_sort_column_3=>'NAME'
,p_sort_direction_3=>'ASC'
);
wwv_flow_imp.component_end;
end;
/
