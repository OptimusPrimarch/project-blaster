prompt --application/shared_components/security/app_access_control/commenter
begin
--   Manifest
--     ACL ROLE: Commenter
--   Manifest End
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2026.04.07'
,p_release=>'26.2.1'
,p_default_workspace_id=>8557037856432863
,p_default_application_id=>100
,p_default_id_offset=>0
,p_default_owner=>'VOIDWATCH_GAME'
);
wwv_flow_imp_shared.create_acl_role(
 p_id=>wwv_flow_imp.id(8604994425559883)
,p_static_id=>'COMMENTER'
,p_name=>'Commenter'
,p_description=>'Trusted players who can also leave feedback comments on rules and profiles.'
,p_version_scn=>'SH256:E1I9yvnWl7TTVCZZdLycGZM5J4upKtPrWG-og_uLylc'
);
wwv_flow_imp.component_end;
end;
/
