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
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_help_text=>'Every ended game: who played, what was spawned, what fell, and the notes.'
,p_page_component_map=>'17'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000087001)
,p_plug_name=>'Playtest Log'
,p_static_id=>'playtest-log'
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>2103954283454391425
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_query_type=>'SQL'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select g.game_id, g.title, to_char(g.started_at, ''YYYY-MM-DD'') played,',
'       nvl((select pl.display_name from vw_player pl where pl.username = g.host), regexp_replace(g.host, ''@.*$'')) host,',
'       f.name faction, g.round_no rounds,',
'       (select count(*) from vw_game_model m where m.game_id = g.game_id and m.knight_id is not null) knights,',
'       (select count(*) from vw_game_model m where m.game_id = g.game_id and m.knight_id is not null and m.state = ''CASUALTY'') knights_lost,',
'       g.threat_budget threat_spawned,',
'       (select nvl(sum(m.models_max - m.models), 0) from vw_game_model m where m.game_id = g.game_id and m.unit_id is not null) enemies_slain,',
'       initcap(g.result) result,',
'       dbms_lob.substr(g.notes, 4000, 1) notes,',
'       ''<a href="'' || apex_escape.html_attribute(apex_page.get_url(p_page => 81, p_items => ''P81_CODE'', p_values => g.share_code))',
'       || ''">Open</a>'' game_link',
'  from vw_game g',
'  left join vw_faction f on f.faction_id = g.faction_id',
' where g.status = ''ENDED'''))
,p_plug_source_type=>'NATIVE_IR'
,p_ai_enabled=>false
);
wwv_flow_imp_page.create_worksheet(
 p_id=>wwv_flow_imp.id(71000000087002)
,p_max_row_count_message=>'The maximum row count for this report is #MAX_ROW_COUNT# rows.  Please apply a filter to reduce the number of records in your query.'
,p_no_data_found_message=>'No data found.'
,p_pagination_type=>'ROWS_X_TO_Y'
,p_pagination_display_pos=>'BOTTOM_RIGHT'
,p_report_list_mode=>'TABS'
,p_lazy_loading=>false
,p_show_detail_link=>'N'
,p_download_formats=>'CSV:HTML:XLSX:PDF'
,p_enable_mail_download=>'Y'
,p_internal_uid=>71000000087002
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000087013)
,p_db_column_name=>'ENEMIES_SLAIN'
,p_display_order=>10
,p_column_identifier=>'J'
,p_column_label=>'Enemies Slain'
,p_column_type=>'NUMBER'
,p_column_alignment=>'CENTER'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000087008)
,p_db_column_name=>'FACTION'
,p_display_order=>5
,p_column_identifier=>'E'
,p_column_label=>'Enemy'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000087004)
,p_db_column_name=>'GAME_ID'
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
 p_id=>wwv_flow_imp.id(71000000087016)
,p_db_column_name=>'GAME_LINK'
,p_display_order=>13
,p_column_identifier=>'M'
,p_column_label=>'Board'
,p_column_type=>'STRING'
,p_display_text_as=>'WITHOUT_MODIFICATION'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000087007)
,p_db_column_name=>'HOST'
,p_display_order=>4
,p_column_identifier=>'D'
,p_column_label=>'Host'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000087010)
,p_db_column_name=>'KNIGHTS'
,p_display_order=>7
,p_column_identifier=>'G'
,p_column_label=>'Knights'
,p_column_type=>'NUMBER'
,p_column_alignment=>'CENTER'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000087011)
,p_db_column_name=>'KNIGHTS_LOST'
,p_display_order=>8
,p_column_identifier=>'H'
,p_column_label=>'Knights Lost'
,p_column_type=>'NUMBER'
,p_column_alignment=>'CENTER'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000087015)
,p_db_column_name=>'NOTES'
,p_display_order=>12
,p_column_identifier=>'L'
,p_column_label=>'Notes'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000087006)
,p_db_column_name=>'PLAYED'
,p_display_order=>3
,p_column_identifier=>'C'
,p_column_label=>'Played'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000087014)
,p_db_column_name=>'RESULT'
,p_display_order=>11
,p_column_identifier=>'K'
,p_column_label=>'Result'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000087009)
,p_db_column_name=>'ROUNDS'
,p_display_order=>6
,p_column_identifier=>'F'
,p_column_label=>'Rounds'
,p_column_type=>'NUMBER'
,p_column_alignment=>'CENTER'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000087012)
,p_db_column_name=>'THREAT_SPAWNED'
,p_display_order=>9
,p_column_identifier=>'I'
,p_column_label=>'Threat Spawned'
,p_column_type=>'NUMBER'
,p_column_alignment=>'CENTER'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(71000000087005)
,p_db_column_name=>'TITLE'
,p_display_order=>2
,p_column_identifier=>'B'
,p_column_label=>'Game'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_rpt(
 p_id=>wwv_flow_imp.id(71000000087003)
,p_application_user=>'APXWS_DEFAULT'
,p_report_seq=>10
,p_report_alias=>'71000000087002'
,p_status=>'PUBLIC'
,p_is_default=>'Y'
,p_report_columns=>'TITLE:PLAYED:HOST:FACTION:ROUNDS:KNIGHTS:KNIGHTS_LOST:THREAT_SPAWNED:ENEMIES_SLAIN:RESULT:NOTES:GAME_LINK'
,p_sort_column_1=>'PLAYED'
,p_sort_direction_1=>'DESC'
);
wwv_flow_imp.component_end;
end;
/
