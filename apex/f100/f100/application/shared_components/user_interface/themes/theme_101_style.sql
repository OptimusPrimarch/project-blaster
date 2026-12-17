prompt --application/shared_components/user_interface/themes/theme_101_style
begin
--   Manifest
--     THEME STYLE: 101
--   Manifest End
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2026.04.07'
,p_release=>'26.2.2'
,p_default_workspace_id=>8557037856432863
,p_default_application_id=>100
,p_default_id_offset=>0
,p_default_owner=>'VOIDWATCH_GAME'
);
wwv_flow_imp_shared.create_theme_style(
 p_id=>wwv_flow_imp.id(9044770354915770)
,p_theme_id=>101
,p_name=>'VOIDWATCH'
,p_static_id=>'voidwatch'
,p_css_file_urls=>wwv_flow_string.join(wwv_flow_t_varchar2(
'#THEME_FILES#css/Vita-Dark#MIN#.css',
'#APP_FILES#voidwatch-apex-style.css'))
,p_is_public=>true
,p_is_accessible=>false
,p_theme_roller_read_only=>false
);
wwv_flow_imp.component_end;
end;
/
