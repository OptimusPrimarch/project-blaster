prompt --application/pages/page_00087
begin
--   Manifest
--     PAGE: 00087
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
 p_id=>87
,p_name=>'Playtest Log'
,p_alias=>'PLAYTESTS'
,p_step_title=>'Playtest Log'
,p_autocomplete_on_off=>'OFF'
,p_javascript_code_onload=>'$(document).on(''apexafterclosedialog'', function () { location.reload(); });'
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_help_text=>'Feedback from every player, then every ended game: who played, what was spawned, what fell, and the notes. Anyone can add feedback. You can change or delete your own.'
,p_page_component_map=>'17'
);
wwv_flow_imp_page.create_report_region(
 p_id=>wwv_flow_imp.id(71000000087011)
,p_name=>'Ended Games'
,p_static_id=>'ended-games'
,p_template=>4075786578761660127
,p_display_sequence=>15
,p_region_template_options=>'#DEFAULT#:t-Region--noPadding:t-Region--scrollBody'
,p_component_template_options=>'#DEFAULT#:t-Report--stretch:t-Report--altRowsDefault:t-Report--rowHighlight'
,p_source_type=>'NATIVE_SQL_REPORT'
,p_query_type=>'SQL'
,p_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select g.game_id, g.title, to_char(g.started_at, ''YYYY-MM-DD'') played,',
'       nvl((select pl.display_name from vw_player pl where pl.username = g.host), regexp_replace(g.host, ''@.*$'')) host,',
'       f.name faction, g.round_no rounds,',
'       (select count(*) from vw_game_model m where m.game_id = g.game_id and m.controller <> ''HORDE'') knights,',
'       (select count(*) from vw_game_model m where m.game_id = g.game_id and m.controller <> ''HORDE'' and m.state = ''CASUALTY'') knights_lost,',
'       g.threat_budget threat_spawned,',
'       (select nvl(sum(m.models_max - m.models), 0) from vw_game_model m where m.game_id = g.game_id and m.controller = ''HORDE'') enemies_slain,',
'       initcap(g.result) result,',
'       dbms_lob.substr(g.notes, 4000, 1) notes,',
'       ''<a href="'' || apex_escape.html_attribute(apex_page.get_url(p_page => 81, p_items => ''P81_CODE'', p_values => g.share_code))',
'       || ''">Open</a>'' game_link',
'  from vw_game g',
'  left join vw_faction f on f.faction_id = g.faction_id',
' where g.status = ''ENDED'''))
,p_ajax_enabled=>'Y'
,p_lazy_loading=>false
,p_query_row_template=>2542081983073888486
,p_query_num_rows=>50
,p_query_options=>'DERIVED_REPORT_COLUMNS'
,p_query_no_data_found=>'No games found.'
,p_query_num_rows_type=>'NEXT_PREVIOUS_LINKS'
,p_pagination_display_position=>'BOTTOM_RIGHT'
,p_csv_output=>'N'
,p_prn_output=>'N'
,p_sort_null=>'L'
,p_plug_query_strip_html=>'N'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087026)
,p_query_column_id=>10
,p_column_alias=>'ENEMIES_SLAIN'
,p_column_display_sequence=>10
,p_column_heading=>'Enemies Slain'
,p_column_alignment=>'CENTER'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087021)
,p_query_column_id=>5
,p_column_alias=>'FACTION'
,p_column_display_sequence=>5
,p_column_heading=>'Enemy'
,p_heading_alignment=>'LEFT'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087017)
,p_query_column_id=>1
,p_column_alias=>'GAME_ID'
,p_column_display_sequence=>1
,p_hidden_column=>'Y'
,p_derived_column=>'N'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087029)
,p_query_column_id=>13
,p_column_alias=>'GAME_LINK'
,p_column_display_sequence=>13
,p_column_heading=>'Board'
,p_heading_alignment=>'LEFT'
,p_display_as=>'WITHOUT_MODIFICATION'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087020)
,p_query_column_id=>4
,p_column_alias=>'HOST'
,p_column_display_sequence=>4
,p_column_heading=>'Host'
,p_heading_alignment=>'LEFT'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087023)
,p_query_column_id=>7
,p_column_alias=>'KNIGHTS'
,p_column_display_sequence=>7
,p_column_heading=>'Knights'
,p_column_alignment=>'CENTER'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087024)
,p_query_column_id=>8
,p_column_alias=>'KNIGHTS_LOST'
,p_column_display_sequence=>8
,p_column_heading=>'Knights Lost'
,p_column_alignment=>'CENTER'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087028)
,p_query_column_id=>12
,p_column_alias=>'NOTES'
,p_column_display_sequence=>12
,p_column_heading=>'Notes'
,p_heading_alignment=>'LEFT'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087019)
,p_query_column_id=>3
,p_column_alias=>'PLAYED'
,p_column_display_sequence=>3
,p_column_heading=>'Played'
,p_heading_alignment=>'LEFT'
,p_default_sort_column_sequence=>1
,p_default_sort_dir=>'desc'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087027)
,p_query_column_id=>11
,p_column_alias=>'RESULT'
,p_column_display_sequence=>11
,p_column_heading=>'Result'
,p_heading_alignment=>'LEFT'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087022)
,p_query_column_id=>6
,p_column_alias=>'ROUNDS'
,p_column_display_sequence=>6
,p_column_heading=>'Rounds'
,p_column_alignment=>'CENTER'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087025)
,p_query_column_id=>9
,p_column_alias=>'THREAT_SPAWNED'
,p_column_display_sequence=>9
,p_column_heading=>'Threat Spawned'
,p_column_alignment=>'CENTER'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087018)
,p_query_column_id=>2
,p_column_alias=>'TITLE'
,p_column_display_sequence=>2
,p_column_heading=>'Game'
,p_heading_alignment=>'LEFT'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000087012)
,p_plug_name=>'Search Ended Games'
,p_static_id=>'ended-games-search'
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>10
,p_location=>null
,p_plug_source_type=>'NATIVE_SMART_FILTERS'
,p_filtered_region_id=>wwv_flow_imp.id(71000000087011)
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'compact_numbers_threshold', '10000',
  'more_filters_suggestion_chip', 'N',
  'show_total_row_count', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000087015)
,p_name=>'P87_F_FACTION'
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(71000000087012)
,p_prompt=>'Enemy'
,p_source=>'FACTION'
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
 p_id=>wwv_flow_imp.id(71000000087016)
,p_name=>'P87_F_HOST'
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_imp.id(71000000087012)
,p_prompt=>'Host'
,p_source=>'HOST'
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
 p_id=>wwv_flow_imp.id(71000000087014)
,p_name=>'P87_F_RESULT'
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(71000000087012)
,p_prompt=>'Result'
,p_source=>'RESULT'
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
 p_id=>wwv_flow_imp.id(71000000087013)
,p_name=>'P87_SEARCH'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(71000000087012)
,p_prompt=>'Search'
,p_placeholder=>'Search games and notes'
,p_source=>'TITLE,HOST,NOTES'
,p_source_type=>'FACET_COLUMN'
,p_display_as=>'NATIVE_SEARCH'
,p_item_template_options=>'#DEFAULT#'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'input_field', 'FACET',
  'search_type', 'ROW')).to_clob
);
wwv_flow_imp_page.create_report_region(
 p_id=>wwv_flow_imp.id(71000000087001)
,p_name=>'Feedback'
,p_static_id=>'feedback'
,p_template=>4075786578761660127
,p_display_sequence=>5
,p_region_template_options=>'#DEFAULT#:t-Region--noPadding:t-Region--scrollBody'
,p_component_template_options=>'#DEFAULT#:t-Report--stretch:t-Report--altRowsDefault:t-Report--rowHighlight'
,p_source_type=>'NATIVE_SQL_REPORT'
,p_query_type=>'SQL'
,p_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select c.comment_id,',
'       c.body,',
'       case c.kind when ''RULING'' then ''Rules question or ruling'' when ''RULE'' then ''Rule change idea'' when ''BALANCE'' then ''Balance (unit, item, Threat Cost)'' when ''APP'' then ''App problem'' when ''OTHER'' then ''Something else'' end kind,',
'       case c.status when ''OPEN'' then ''Open'' when ''RESOLVED'' then ''Done'' when ''WONTFIX'' then ''No change'' end status,',
'       case when c.target_type = ''GAME'' then nvl(g.title, ''Deleted game'')',
'            || case when c.round_no is not null then '', round '' || c.round_no end end game,',
'       nvl((select pl.display_name from vw_player pl where pl.username = c.created_by), ''Unknown player'') author,',
'       to_char(c.created_at, ''YYYY-MM-DD'') added,',
'       case when vw_feedback_api.can_edit(c.comment_id) = ''Y'' then',
'         ''<a href="'' || apex_escape.html_attribute(apex_page.get_url(p_page => 88, p_clear_cache => ''88'',',
'            p_items => ''P88_COMMENT_ID'', p_values => c.comment_id, p_triggering_element => ''document''))',
'         || ''">Edit</a>'' end edit_link',
'  from vw_comment c',
'  left join vw_game g on g.game_id = c.target_id and c.target_type = ''GAME''',
' where c.target_type in (''GAME'', ''GENERAL'')'))
,p_ajax_enabled=>'Y'
,p_lazy_loading=>false
,p_query_row_template=>2542081983073888486
,p_query_num_rows=>15
,p_query_options=>'DERIVED_REPORT_COLUMNS'
,p_query_no_data_found=>'No feedback yet. Tap Add feedback to write the first one.'
,p_query_num_rows_type=>'NEXT_PREVIOUS_LINKS'
,p_pagination_display_position=>'BOTTOM_RIGHT'
,p_csv_output=>'N'
,p_prn_output=>'N'
,p_sort_null=>'L'
,p_plug_query_strip_html=>'N'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087008)
,p_query_column_id=>7
,p_column_alias=>'ADDED'
,p_column_display_sequence=>7
,p_column_heading=>'Added'
,p_heading_alignment=>'LEFT'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087007)
,p_query_column_id=>6
,p_column_alias=>'AUTHOR'
,p_column_display_sequence=>6
,p_column_heading=>'From'
,p_heading_alignment=>'LEFT'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087003)
,p_query_column_id=>2
,p_column_alias=>'BODY'
,p_column_display_sequence=>2
,p_column_heading=>'Feedback'
,p_heading_alignment=>'LEFT'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087002)
,p_query_column_id=>1
,p_column_alias=>'COMMENT_ID'
,p_column_display_sequence=>1
,p_column_heading=>'No.'
,p_column_alignment=>'CENTER'
,p_default_sort_column_sequence=>1
,p_default_sort_dir=>'desc'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087009)
,p_query_column_id=>8
,p_column_alias=>'EDIT_LINK'
,p_column_display_sequence=>8
,p_column_heading=>'Change'
,p_heading_alignment=>'LEFT'
,p_display_as=>'WITHOUT_MODIFICATION'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087006)
,p_query_column_id=>5
,p_column_alias=>'GAME'
,p_column_display_sequence=>5
,p_column_heading=>'Game'
,p_heading_alignment=>'LEFT'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087004)
,p_query_column_id=>3
,p_column_alias=>'KIND'
,p_column_display_sequence=>3
,p_column_heading=>'About'
,p_heading_alignment=>'LEFT'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_report_columns(
 p_id=>wwv_flow_imp.id(71000000087005)
,p_query_column_id=>4
,p_column_alias=>'STATUS'
,p_column_display_sequence=>4
,p_column_heading=>'Status'
,p_heading_alignment=>'LEFT'
,p_disable_sort_column=>'N'
,p_derived_column=>'N'
,p_include_in_export=>'Y'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000087010)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000087001)
,p_button_name=>'ADD_FEEDBACK'
,p_static_id=>'add-feedback'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_is_hot=>'Y'
,p_button_image_alt=>'Add feedback'
,p_button_position=>'NEXT'
,p_button_redirect_url=>'f?p=&APP_ID.:88:&APP_SESSION.::&DEBUG.:88::'
,p_button_execute_validations=>'N'
,p_icon_css_classes=>'fa-plus'
);
wwv_flow_imp.component_end;
end;
/
