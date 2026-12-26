prompt --application/pages/page_00010
begin
--   Manifest
--     PAGE: 00010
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
 p_id=>10
,p_name=>'Rules Dictionary'
,p_alias=>'RULES'
,p_step_title=>'Rules Dictionary'
,p_autocomplete_on_off=>'OFF'
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_help_text=>'Every rules term: traits, keywords, conditions, actions, munition types and core concepts.'
,p_page_component_map=>'24'
);
wwv_flow_imp_page.create_report_region(
 p_id=>wwv_flow_imp.id(71000000010001)
,p_name=>'Rules Dictionary'
,p_static_id=>'rules-dictionary'
,p_template=>4075786578761660127
,p_display_sequence=>15
,p_region_template_options=>'#DEFAULT#:t-Region--removeHeader js-removeLandmark:t-Region--noPadding:t-Region--scrollBody'
,p_component_template_options=>'#DEFAULT#:t-Report--stretch:t-Report--altRowsDefault:t-Report--rowHighlight'
,p_source_type=>'NATIVE_SQL_REPORT'
,p_query_type=>'SQL'
,p_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select t.term_id,',
'       t.code,',
'       initcap(replace(t.term_type, ''_'', '' '')) term_type,',
'       dbms_lob.substr(t.definition, 4000, 1) definition,',
'       (select listagg(a.alias_text, '', '') within group (order by a.alias_text)',
'          from vw_term_alias a where a.term_id = t.term_id) aliases',
'  from vw_term t',
' where t.status = ''ACTIVE'''))
,p_ajax_enabled=>'Y'
,p_lazy_loading=>false
,p_query_row_template=>2542081983073888486
,p_query_num_rows=>50
,p_query_options=>'DERIVED_REPORT_COLUMNS'
,p_query_no_data_found=>'Nothing matches your search.'
,p_query_num_rows_type=>'NEXT_PREVIOUS_LINKS'
,p_pagination_display_position=>'BOTTOM_RIGHT'
,p_csv_output=>'N'
,p_prn_output=>'N'
,p_sort_null=>'L'
,p_plug_query_strip_html=>'N'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000010009)
,p_query_column_id=>5
,p_column_alias=>'ALIASES'
,p_column_display_sequence=>5
,p_column_heading=>'Also Called'
,p_heading_alignment=>'LEFT'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000010006)
,p_query_column_id=>2
,p_column_alias=>'CODE'
,p_column_display_sequence=>2
,p_column_heading=>'Term'
,p_column_html_expression=>'<span class="vw-term" tabindex="0" data-code="#CODE#">#CODE#</span>'
,p_heading_alignment=>'LEFT'
,p_default_sort_column_sequence=>1
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000010008)
,p_query_column_id=>4
,p_column_alias=>'DEFINITION'
,p_column_display_sequence=>4
,p_column_heading=>'Definition'
,p_column_html_expression=>'<span class="vw-rtext">#DEFINITION#</span>'
,p_heading_alignment=>'LEFT'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000010005)
,p_query_column_id=>1
,p_column_alias=>'TERM_ID'
,p_column_display_sequence=>1
,p_hidden_column=>'Y'
,p_derived_column=>'N'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000010007)
,p_query_column_id=>3
,p_column_alias=>'TERM_TYPE'
,p_column_display_sequence=>3
,p_column_heading=>'Type'
,p_heading_alignment=>'LEFT'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000010002)
,p_plug_name=>'Search Rules Dictionary'
,p_static_id=>'rules-dictionary-search'
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>10
,p_location=>null
,p_plug_source_type=>'NATIVE_SMART_FILTERS'
,p_filtered_region_id=>wwv_flow_imp.id(71000000010001)
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'compact_numbers_threshold', '10000',
  'more_filters_suggestion_chip', 'N',
  'show_total_row_count', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000010004)
,p_name=>'P10_F_TERM_TYPE'
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(71000000010002)
,p_prompt=>'Type'
,p_source=>'TERM_TYPE'
,p_source_type=>'FACET_COLUMN'
,p_display_as=>'NATIVE_CHECKBOX'
,p_lov_sort_direction=>'ASC'
,p_item_template_options=>'#DEFAULT#'
,p_fc_show_label=>true
,p_fc_compute_counts=>true
,p_fc_show_counts=>true
,p_fc_zero_count_entries=>'H'
,p_fc_show_more_count=>7
,p_fc_filter_values=>false
,p_fc_sort_by_top_counts=>true
,p_fc_show_selected_first=>false
,p_fc_display_as=>'INLINE'
,p_fc_exclude_allowed=>true
,p_suggestions_type=>'DYNAMIC'
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000010003)
,p_name=>'P10_SEARCH'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(71000000010002)
,p_prompt=>'Search'
,p_placeholder=>'Search terms and definitions'
,p_source=>'CODE,ALIASES,DEFINITION'
,p_source_type=>'FACET_COLUMN'
,p_display_as=>'NATIVE_SEARCH'
,p_item_template_options=>'#DEFAULT#'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'input_field', 'FACET',
  'search_type', 'ROW')).to_clob
);
wwv_flow_imp.component_end;
end;
/
