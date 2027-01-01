#!/usr/bin/env python3
"""Generate the Voidwatch APEX pages into the split SQL export in apex/f100.

Usage:  python3 -I tools/gen_apex_pages.py        (then: tools/apex_app.py import)

Pages are described as data below (mostly classic reports with a Smart Filters
search bar, over the VW_*_V views). The generator writes one page_NNNNN.sql per page, adds the pages to
install.sql and the navigation menu, and writes the global page (page 0) with
the scripts for every page (apex/src: vw-terms, vw-mobile, vw-saved, vw-back).

Edit the page here, regenerate, import. Pages built in the App Builder instead
are kept as they are: export them with tools/apex_app.py export.
"""
import os
import re

ROOT = os.path.join('apex', 'f100', 'f100')
APP_DIR = os.path.join(ROOT, 'application')

HEADER = """begin
--   Manifest
--     PAGE: {page:05d}
--   Manifest End
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2026.04.07'
,p_release=>'26.2.2'
,p_default_workspace_id=>8557037856432863
,p_default_application_id=>100
,p_default_id_offset=>0
,p_default_owner=>'VOIDWATCH_GAME'
);
"""
FOOTER = "wwv_flow_imp.component_end;\nend;\n/\n"

# Universal Theme template ids (apex_application_templates, app 100)
T_PAGE_STANDARD = 4075783602716660119
T_REGION_IR = 2103954283454391425
T_REGION_BLANK_NO_GRID = 3374665444246510938
T_REGION_STANDARD = 4075786578761660127
T_REPORT_STANDARD = 2542081983073888486   # classic report row template
AUTH_ADMIN = 8605196331559885          # authorization "Administration Rights"

ID_BASE = 71000000000000               # our component ids: ID_BASE + page*1000 + n


def lit(s):
    return "'" + str(s).replace("'", "''") + "'"


def text_block(s):
    """Multi-line text as wwv_flow_string.join(...)."""
    lines = s.strip('\n').split('\n')
    return 'wwv_flow_string.join(wwv_flow_t_varchar2(\n' + ',\n'.join(lit(l) for l in lines) + '))'


class Page:
    def __init__(self, page_id, name, alias, title=None, admin=False, help_text=None, public=False):
        self.id, self.name, self.alias = page_id, name, alias
        self.public = public
        self.title, self.admin, self.help_text = title or name, admin, help_text
        self.n = 0
        self.out = []

    def nid(self):
        self.n += 1
        return ID_BASE + self.id * 1000 + self.n

    def page(self):
        a = [f"wwv_flow_imp_page.create_page(\n p_id=>{self.id}", f",p_name=>{lit(self.name)}",
             f",p_alias=>{lit(self.alias)}", f",p_step_title=>{lit(self.title)}",
             ",p_autocomplete_on_off=>'OFF'", f",p_step_template=>{T_PAGE_STANDARD}",
             ",p_page_template_options=>'#DEFAULT#'"]
        if self.admin:
            a.append(f",p_required_role=>wwv_flow_imp.id({AUTH_ADMIN})")
        if self.public:
            a.append(",p_page_is_public_y_n=>'Y'")
        a += [",p_protection_level=>'C'"]
        if self.help_text:
            a.append(f",p_help_text=>{lit(self.help_text)}")
        a += [",p_page_component_map=>'18'", ");"]
        self.out.append('\n'.join(a))

    def static_region(self, name, html, seq, template=T_REGION_BLANK_NO_GRID, point='BODY'):
        rid = self.nid()
        self.out.append(f"""wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id({rid})
,p_plug_name=>{lit(name)}
,p_static_id=>{lit(re.sub('[^a-z0-9]+', '-', name.lower()).strip('-'))}
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>{template}
,p_plug_display_sequence=>{seq}
,p_plug_display_point=>{lit(point)}
,p_plug_source=>{text_block(html)}
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);""")

    def plsql_region(self, name, plsql, seq, point='BODY', template=T_REGION_BLANK_NO_GRID):
        rid = self.nid()
        self.out.append(f"""wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id({rid})
,p_plug_name=>{lit(name)}
,p_static_id=>{lit(re.sub('[^a-z0-9]+', '-', name.lower()).strip('-'))}
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>{template}
,p_plug_display_sequence=>{seq}
,p_plug_display_point=>{lit(point)}
,p_plug_source=>{text_block(plsql)}
,p_plug_source_type=>'NATIVE_PLSQL'
);""")

    def smart_report(self, name, sql, columns, *, search=None, filters=(), seq=10, sort=None,
                     placeholder=None, header=False, rows=50, no_data='Nothing matches your search.'):
        """Classic report, with a Smart Filters search bar above it when search is given.

        columns: list of (NAME, label, kind), in the same order as the SELECT list.
          kind: text | num | long (text, no sorting) | html (raw HTML) | hidden
                | rules (long, and the rules terms it names become links: vw-terms.js)
                | chip (render as a rules-term chip)
        search:  columns the search box looks in. Name plain-text columns, not the HTML ones.
        filters: list of (NAME, label, kind) offered as suggestion chips.
          kind: text | num | list (comma-separated values, each one is a choice)
        sort:    list of (NAME, ASC|DESC). Without it the query's own ORDER BY is used and the
                 headings do not sort (APEX does not allow both).
        """
        names = [c[0] for c in columns]
        assert not {c for c in list(search or []) + [f[0] for f in filters] + [c for c, _ in sort or []]} - set(names), name
        rid = self.nid()
        sid = re.sub('[^a-z0-9]+', '-', name.lower()).strip('-')
        if search:
            self._smart_filters(name, sid, rid, search, filters, seq, placeholder or f'Search {name.lower()}')
        opts = '#DEFAULT#:' + ('' if header else 't-Region--removeHeader js-removeLandmark:') + 't-Region--noPadding:t-Region--scrollBody'
        self.out.append(f"""wwv_flow_imp_page.create_report_region(
 p_id=>wwv_flow_imp.id({rid})
,p_name=>{lit(name)}
,p_static_id=>{lit(sid)}
,p_template=>{T_REGION_STANDARD}
,p_display_sequence=>{seq + 5}
,p_region_template_options=>{lit(opts)}
,p_component_template_options=>'#DEFAULT#:t-Report--stretch:t-Report--altRowsDefault:t-Report--rowHighlight'
,p_source_type=>'NATIVE_SQL_REPORT'
,p_query_type=>'SQL'
,p_source=>{text_block(sql)}
,p_ajax_enabled=>'Y'
,p_lazy_loading=>false
,p_query_row_template=>{T_REPORT_STANDARD}
,p_query_num_rows=>{rows}
,p_query_options=>'DERIVED_REPORT_COLUMNS'
,p_query_no_data_found=>{lit(no_data)}
,p_query_num_rows_type=>'NEXT_PREVIOUS_LINKS'
,p_pagination_display_position=>'BOTTOM_RIGHT'
,p_csv_output=>'N'
,p_prn_output=>'N'
,p_sort_null=>'L'
,p_plug_query_strip_html=>'N'
);""")
        order = {c: (k, d) for k, (c, d) in enumerate(sort or [], 1)}
        for i, (cname, label, kind) in enumerate(columns, 1):
            a = [f"wwv_flow_imp_page.create_report_columns(\n p_id=>wwv_flow_imp.id({self.nid()})",
                 f",p_query_column_id=>{i}", f",p_column_alias=>{lit(cname)}", f",p_column_display_sequence=>{i}"]
            if kind == 'hidden':
                a += [",p_hidden_column=>'Y'", ",p_derived_column=>'N'", ");"]
                self.out.append('\n'.join(a))
                continue
            a.append(f",p_column_heading=>{lit(label)}")
            if kind == 'chip':
                chip = f'<span class="vw-term" tabindex="0" data-code="#{cname}#">#{cname}#</span>'
                a.append(f",p_column_html_expression=>{lit(chip)}")
            if kind == 'rules':
                text = f'<span class="vw-rtext">#{cname}#</span>'
                a.append(f",p_column_html_expression=>{lit(text)}")
            if kind == 'num':
                a.append(",p_column_alignment=>'CENTER'")
            a.append(f",p_heading_alignment=>{lit('CENTER' if kind == 'num' else 'LEFT')}")
            if cname in order:
                a.append(f",p_default_sort_column_sequence=>{order[cname][0]}")
                if order[cname][1] == 'DESC':
                    a.append(",p_default_sort_dir=>'desc'")
            if sort and kind not in ('html', 'long', 'rules'):
                a.append(",p_disable_sort_column=>'N'")
            if kind == 'html':
                a.append(",p_display_as=>'WITHOUT_MODIFICATION'")
            a += [",p_derived_column=>'N'", ",p_include_in_export=>'Y'", ");"]
            self.out.append('\n'.join(a))
        return rid

    def _smart_filters(self, name, sid, report_id, search, filters, seq, placeholder):
        """One search box; typing or tapping a suggestion chip refreshes only the report."""
        fid = self.nid()
        self.out.append(f"""wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id({fid})
,p_plug_name=>{lit('Search ' + name)}
,p_static_id=>{lit(sid + '-search')}
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>{T_REGION_BLANK_NO_GRID}
,p_plug_display_sequence=>{seq}
,p_location=>null
,p_plug_source_type=>'NATIVE_SMART_FILTERS'
,p_filtered_region_id=>wwv_flow_imp.id({report_id})
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'compact_numbers_threshold', '10000',
  'more_filters_suggestion_chip', 'N',
  'show_total_row_count', 'Y')).to_clob
);""")
        self.out.append(f"""wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id({self.nid()})
,p_name=>'P{self.id}_SEARCH'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id({fid})
,p_prompt=>'Search'
,p_placeholder=>{lit(placeholder)}
,p_source=>{lit(','.join(search))}
,p_source_type=>'FACET_COLUMN'
,p_display_as=>'NATIVE_SEARCH'
,p_item_template_options=>'#DEFAULT#'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'input_field', 'FACET',
  'search_type', 'ROW')).to_clob
,p_fc_show_chart=>false
);""")
        for i, (cname, label, kind) in enumerate(filters, 2):
            a = [f"wwv_flow_imp_page.create_page_item(\n p_id=>wwv_flow_imp.id({self.nid()})",
                 f",p_name=>'P{self.id}_F_{cname}'"]
            if kind == 'num':
                a.append(",p_source_data_type=>'NUMBER'")
            a += [f",p_item_sequence=>{i * 10}", f",p_item_plug_id=>wwv_flow_imp.id({fid})", f",p_prompt=>{lit(label)}",
                  f",p_source=>{lit(cname)}", ",p_source_type=>'FACET_COLUMN'", ",p_display_as=>'NATIVE_CHECKBOX'",
                  ",p_lov_sort_direction=>'ASC'", ",p_item_template_options=>'#DEFAULT#'",
                  ",p_fc_show_label=>true", ",p_fc_compute_counts=>true", ",p_fc_show_counts=>true",
                  ",p_fc_zero_count_entries=>'H'", ",p_fc_show_more_count=>7", ",p_fc_filter_values=>false",
                  f",p_fc_sort_by_top_counts=>{'false' if kind == 'num' else 'true'}", ",p_fc_show_selected_first=>false",
                  ",p_fc_show_chart=>false", ",p_fc_display_as=>'INLINE'"]
            if kind == 'list':
                a += [",p_multi_value_type=>'SEPARATED'", ",p_multi_value_separator=>','",
                      ",p_multi_value_trim_space=>true", ",p_fc_filter_combination=>'OR'"]
            a += [",p_suggestions_type=>'DYNAMIC'", ");"]
            self.out.append('\n'.join(a))

    def write(self):
        path = os.path.join(APP_DIR, 'pages', f'page_{self.id:05d}.sql')
        with open(path, 'w', encoding='utf-8', newline='\n') as f:
            f.write(f'prompt --application/pages/page_{self.id:05d}\n')
            f.write(HEADER.format(page=self.id))
            f.write('\n'.join(self.out) + '\n')
            f.write(FOOTER)
        return path


# ---------------------------------------------------------------------------
# Page definitions
# ---------------------------------------------------------------------------

def global_page():
    p = Page(0, 'Global Page', None)
    p.out.append("""wwv_flow_imp_page.create_page(
 p_id=>0
,p_name=>'Global Page'
,p_reload_on_submit=>null
,p_warn_on_unsaved_changes=>null
,p_autocomplete_on_off=>'OFF'
,p_protection_level=>'D'
,p_page_component_map=>'14'
);""")
    css = open(os.path.join('apex', 'src', 'vw-terms.css'), encoding='utf-8').read()
    js = open(os.path.join('apex', 'src', 'vw-terms.js'), encoding='utf-8').read()
    assert '&' not in css + js, 'no & in page source (APEX substitution)'
    p.static_region('Rules Term Popups', f'<style>\n{css}</style>\n<script>\n{js}</script>', 9000)
    mobile = open(os.path.join('apex', 'src', 'vw-mobile.js'), encoding='utf-8').read()
    mobile_css = open(os.path.join('apex', 'src', 'vw-mobile.css'), encoding='utf-8').read()
    assert '&' not in mobile + mobile_css, 'no & in page source (APEX substitution)'
    saved = open(os.path.join('apex', 'src', 'vw-saved.js'), encoding='utf-8').read()
    assert '&' not in saved, 'no & in page source (APEX substitution)'
    p.static_region('Mobile Menu Fix', f'<style>\n{mobile_css}</style>\n<script>\n{mobile}</script>', 8990)
    p.plsql_region('Rules Term Data', 'vw_fmt.print_terms_js;', 9010)
    p.static_region('Saved Message', f'<script>\n{saved}</script>', 9020)
    back = open(os.path.join('apex', 'src', 'vw-back.js'), encoding='utf-8').read()
    back_css = open(os.path.join('apex', 'src', 'vw-back.css'), encoding='utf-8').read()
    assert '&' not in back + back_css, 'no & in page source (APEX substitution)'
    p.plsql_region('Back To Game', 'vw_back_to_game;', 9030)
    p.static_region('Back To Game Script', f'<style>\n{back_css}</style>\n<script>\n{back}</script>', 9040)
    return p


def pages():
    out = []

    p = Page(10, 'Rules Dictionary', 'RULES', help_text='Every rules term: traits, keywords, conditions, actions, munition types and core concepts.')
    p.page()
    p.smart_report('Rules Dictionary', """
select t.term_id,
       t.code,
       initcap(replace(t.term_type, '_', ' ')) term_type,
       dbms_lob.substr(t.definition, 4000, 1) definition,
       (select listagg(a.alias_text, ', ') within group (order by a.alias_text)
          from vw_term_alias a where a.term_id = t.term_id) aliases
  from vw_term t
 where t.status = 'ACTIVE'""",
         [('TERM_ID', 'Id', 'hidden'), ('CODE', 'Term', 'chip'), ('TERM_TYPE', 'Type', 'text'),
          ('DEFINITION', 'Definition', 'rules'), ('ALIASES', 'Also Called', 'text')],
         search=['CODE', 'ALIASES', 'DEFINITION'], filters=[('TERM_TYPE', 'Type', 'text')],
         placeholder='Search terms and definitions', sort=[('CODE', 'ASC')])
    out.append(p)

    p = Page(20, 'Threats', 'THREATS', help_text='Threat unit profiles. Hover or tap any trait or keyword for its rule.')
    p.page()
    p.static_region('Print Threats', '<a class="t-Button t-Button--small t-Button--iconLeft" '
                    'href="f?p=&APP_ID.:75:&APP_SESSION.::NO:75:P75_FACTION:ALL">'
                    '<span class="t-Icon fa fa-print" aria-hidden="true"></span>Print threat cards</a>', 5)
    p.smart_report('Threat Units', """
select unit_id, faction_code faction, name, threat_cost cost,
       spd, bod, mnd, wil, sig, arm, wnd, ap,
       primary_weapon_html primary_weapon, secondary_weapon_html secondary_weapon,
       traits_html, keywords_html,
       traits, keywords, primary_weapon primary_text, secondary_weapon secondary_text
  from vw_unit_v
 where status = 'ACTIVE'""",
         [('UNIT_ID', 'Id', 'hidden'), ('FACTION', 'Faction', 'hidden'), ('NAME', 'Unit', 'text'),
          ('COST', 'Cost', 'num'), ('SPD', 'SPD', 'num'), ('BOD', 'BOD', 'num'), ('MND', 'MND', 'num'),
          ('WIL', 'WIL', 'num'), ('SIG', 'SIG', 'num'), ('ARM', 'ARM', 'num'), ('WND', 'WND', 'num'),
          ('AP', 'AP', 'num'), ('PRIMARY_WEAPON', 'Primary Weapon', 'html'),
          ('SECONDARY_WEAPON', 'Secondary Weapon', 'html'), ('TRAITS_HTML', 'Traits', 'html'),
          ('KEYWORDS_HTML', 'Keywords', 'html'), ('TRAITS', 'Traits', 'hidden'), ('KEYWORDS', 'Keywords', 'hidden'),
          ('PRIMARY_TEXT', 'Primary', 'hidden'), ('SECONDARY_TEXT', 'Secondary', 'hidden')],
         search=['NAME', 'PRIMARY_TEXT', 'SECONDARY_TEXT', 'TRAITS', 'KEYWORDS'],
         filters=[('COST', 'Cost', 'num'), ('KEYWORDS', 'Keyword', 'list'), ('TRAITS', 'Trait', 'list'),
                  ('FACTION', 'Faction', 'text')],
         placeholder='Search units, weapons, traits', sort=[('COST', 'ASC'), ('NAME', 'ASC')])
    out.append(p)

    p = Page(30, 'Armory', 'ARMORY', help_text='Knight weapons, equipment, Orders and munitions, with who may take them.')
    p.page()
    p.smart_report('Armory', """
select item_id,
       display_name name,
       initcap(item_type) item_type,
       initcap(nvl(slot_code, ability_kind)) slot,
       traits_html,
       rules_text,
       munition_types,
       allowed_classes,
       required_armor,
       traits,
       -- 'Any' means every class, so picking one class also finds those items
       case when allowed_classes = 'Any'
            then (select listagg(c.name, ', ') within group (order by c.sort_order) from vw_class c where c.status = 'ACTIVE')
            else allowed_classes end usable_by
  from vw_item_v
 where faction_code = 'VOIDWATCH'
   and item_type <> 'ARMOR'
   and status = 'ACTIVE'""",
         [('ITEM_ID', 'Id', 'hidden'), ('NAME', 'Name', 'text'), ('ITEM_TYPE', 'Type', 'text'),
          ('SLOT', 'Slot / Kind', 'text'), ('TRAITS_HTML', 'Traits', 'html'), ('RULES_TEXT', 'Rules', 'rules'),
          ('MUNITION_TYPES', 'Munition Type', 'text'), ('ALLOWED_CLASSES', 'Classes', 'text'),
          ('REQUIRED_ARMOR', 'Armor', 'text'), ('TRAITS', 'Traits', 'hidden'), ('USABLE_BY', 'Class', 'hidden')],
         search=['NAME', 'TRAITS', 'RULES_TEXT', 'MUNITION_TYPES'],
         filters=[('ITEM_TYPE', 'Type', 'text'), ('SLOT', 'Slot', 'text'), ('USABLE_BY', 'Class', 'list'),
                  ('TRAITS', 'Trait', 'list')],
         placeholder='Search gear, traits, rules', sort=[('ITEM_TYPE', 'ASC'), ('SLOT', 'ASC'), ('NAME', 'ASC')])
    out.append(p)

    p = Page(40, 'Classes and Armor', 'CLASSES', help_text='Knight classes and armor patterns. Knight wounds = class base wounds + armor wounds modifier.')
    p.page()
    p.smart_report('Classes', """
select class_id, name, base_wounds, bonus_attribute, traits_html, traits
  from vw_class_v
 where status = 'ACTIVE'
 order by sort_order""",
         [('CLASS_ID', 'Id', 'hidden'), ('NAME', 'Class', 'text'), ('BASE_WOUNDS', 'Base Wounds', 'num'),
          ('BONUS_ATTRIBUTE', 'Bonus +1', 'text'), ('TRAITS_HTML', 'Traits', 'html'), ('TRAITS', 'Traits', 'hidden')],
         search=['NAME', 'BONUS_ATTRIBUTE', 'TRAITS'], filters=[('BONUS_ATTRIBUTE', 'Bonus', 'text')],
         placeholder='Search classes', seq=10, header=True)
    # A handful of rows: no search bar needed.
    p.smart_report('Armor', """
select item_id, name, spd, bod, mnd, wil, sig, arm, wounds_mod, traits_html traits, allowed_classes
  from vw_armor_v""",
         [('ITEM_ID', 'Id', 'hidden'), ('NAME', 'Armor', 'text'), ('SPD', 'SPD', 'num'), ('BOD', 'BOD', 'num'),
          ('MND', 'MND', 'num'), ('WIL', 'WIL', 'num'), ('SIG', 'SIG', 'num'), ('ARM', 'ARM', 'num'),
          ('WOUNDS_MOD', 'Wounds +', 'num'), ('TRAITS', 'Traits', 'html'), ('ALLOWED_CLASSES', 'Classes', 'text')],
         seq=20, header=True, sort=[('ARM', 'ASC'), ('NAME', 'ASC')])
    out.append(p)

    p = Page(50, 'Powers', 'POWERS', help_text='Spells, Creeds and Directives. STRAIN is the number of successes needed on the Channel roll. A Directive needs no roll.')
    p.page()
    p.smart_report('Powers', """
select power_id, name, initcap(kind) kind, strain, decode(sustain, 'Y', 'Yes') sustain,
       decode(contested, 'Y', 'Yes') contested, description, access_list
  from vw_power_v
 where status = 'ACTIVE'""",
         [('POWER_ID', 'Id', 'hidden'), ('NAME', 'Power', 'text'), ('KIND', 'Type', 'text'), ('STRAIN', 'Strain', 'num'),
          ('SUSTAIN', 'Sustain', 'text'), ('CONTESTED', 'Contest', 'text'), ('DESCRIPTION', 'Effect', 'rules'), ('ACCESS_LIST', 'Who Can Use It', 'text')],
         search=['NAME', 'KIND', 'DESCRIPTION', 'ACCESS_LIST'],
         filters=[('KIND', 'Type', 'text'), ('ACCESS_LIST', 'Who can use it', 'list'), ('STRAIN', 'Strain', 'num'), ('SUSTAIN', 'Sustain', 'text')],
         sort=[('NAME', 'ASC')])
    out.append(p)

    p = Page(60, 'Data Health', 'DATA-HEALTH', admin=True, help_text='Things to fix or review in the rules data.')
    p.page()
    p.smart_report('Data Health', """
select check_code, severity, object_type, object_name, detail
  from vw_data_health_v""",
         [('CHECK_CODE', 'Check', 'text'), ('SEVERITY', 'Severity', 'text'), ('OBJECT_TYPE', 'Type', 'text'),
          ('OBJECT_NAME', 'Name', 'text'), ('DETAIL', 'Detail', 'text')],
         search=['OBJECT_NAME', 'DETAIL', 'CHECK_CODE'],
         filters=[('SEVERITY', 'Severity', 'text'), ('OBJECT_TYPE', 'Type', 'text'), ('CHECK_CODE', 'Check', 'text')],
         sort=[('SEVERITY', 'DESC'), ('CHECK_CODE', 'ASC'), ('OBJECT_NAME', 'ASC')])
    out.append(p)
    p = Page(9000, 'Privacy', 'PRIVACY', title='Privacy Policy', public=True)
    p.page()
    p.static_region('Privacy Policy', PRIVACY_HTML, 10, template=T_REGION_STANDARD)
    out.append(p)
    # Landing page after Sign Out. Public, so it does not bounce straight back to Google.
    p = Page(9001, 'Signed Out', 'SIGNED-OUT', title='Signed Out', public=True)
    p.page()
    p.plsql_region('Signed Out', SIGNED_OUT_PLSQL, 10, template=T_REGION_STANDARD)
    out.append(p)
    return out


SIGNED_OUT_PLSQL = """
htp.p('<p>You are signed out of Voidwatch.</p>'
   || '<p>You may still be signed in to Google in this browser. To use a different Google account, '
   || 'sign out of Google first or use a private window.</p>'
   || '<p><a class="t-Button t-Button--hot" href="'
   || apex_escape.html_attribute(apex_page.get_url(p_page => 1, p_session => 0))
   || '">Sign in with Google</a></p>');"""


PRIVACY_HTML = """
<p><strong>Voidwatch</strong> is a free companion app for a tabletop wargame, run by one person for a small group of players. It is not a business.</p>
<h3>What we store</h3>
<ul>
<li><strong>Your Google account email</strong>, used only as your sign-in identity. Other players never see it.</li>
<li><strong>A display name</strong> (your Google first name to start with). Other players see this; you can change it.</li>
<li><strong>When you sign in</strong> (first and last sign-in time).</li>
<li><strong>What you create in the app</strong>: squads, knights, games and feedback comments.</li>
</ul>
<h3>What we do not do</h3>
<ul>
<li>We do not sell or share your information with anyone.</li>
<li>We do not use it for advertising or tracking. Sign-in asks Google only for your name and email address.</li>
</ul>
<h3>Where it is kept</h3>
<p>In an Oracle Cloud database (United States) that only the game admin can access.</p>
<h3>Removing your data</h3>
<p>Ask the game admin and your account and everything you created will be deleted.</p>
<p><em>Last updated December 2026.</em></p>
"""


NAV = [  # page, label, icon, static id, admin
    (90, 'Rulebook', 'fa-file-text-o', 'rulebook', False),
    (92, 'Quick Reference', 'fa-table', 'quick-reference', False),
    (10, 'Rules Dictionary', 'fa-book', 'rules', False),
    (20, 'Threats', 'fa-bug', 'threats', False),
    (30, 'Armory', 'fa-shield', 'armory', False),
    (40, 'Classes and Armor', 'fa-users', 'classes', False),
    (50, 'Powers', 'fa-bolt', 'powers', False),
    (60, 'Data Health', 'fa-heartbeat', 'data-health', True),
    (70, 'My Squads', 'fa-flag', 'squads', False),
    (80, 'Games', 'fa-gamepad', 'games', False),
    (85, 'Spawn', 'fa-random', 'spawn', False),
    (86, 'Dice Calculator', 'fa-calculator', 'dice', False),
    (87, 'Playtest Log', 'fa-list-alt', 'playtests', False),
]
NAV_SEQ = {70: 5, 80: 6, 85: 7, 86: 8, 92: 9, 90: 9}  # menu order when it differs from page * 10 (play pages first)


def patch_nav():
    path = os.path.join(APP_DIR, 'shared_components', 'navigation', 'lists', 'navigation_menu.sql')
    s = open(path, encoding='utf-8').read()
    add = []
    for page, label, icon, sid, admin in NAV:
        if f"p_static_id=>'{sid}'" in s:
            continue
        # Id from the page number, not the list position: a new entry must never reuse an existing item's id.
        a = [f"wwv_flow_imp_shared.create_list_item(\n p_id=>wwv_flow_imp.id({ID_BASE + 900100 + page})",
             f",p_list_item_display_sequence=>{NAV_SEQ.get(page, page * 10)}", f",p_list_item_link_text=>{lit(label)}",
             f",p_static_id=>{lit(sid)}",
             f",p_list_item_link_target=>'f?p=&APP_ID.:{page}:&APP_SESSION.::&DEBUG.:::'",
             f",p_list_item_icon=>{lit(icon)}"]
        if admin:
            a.append(f",p_security_scheme=>wwv_flow_imp.id({AUTH_ADMIN})")
        a += [",p_list_item_current_type=>'TARGET_PAGE'", ");"]
        add.append('\n'.join(a))
    if add:
        s = s.replace('wwv_flow_imp.component_end;', '\n'.join(add) + '\nwwv_flow_imp.component_end;', 1)
        open(path, 'w', encoding='utf-8', newline='\n').write(s)


def patch_install(page_ids):
    """Add missing page files to install.sql, keeping page files in id order."""
    path = os.path.join(ROOT, 'install.sql')
    lines = open(path, encoding='utf-8').read().split('\n')
    is_page = re.compile(r'^@@application/pages/page_\d{5}\.sql$').match
    idx = [i for i, l in enumerate(lines) if is_page(l)]
    pages_now = [lines[i] for i in idx]
    want = sorted(set(pages_now) | {f'@@application/pages/page_{p:05d}.sql' for p in page_ids})
    if want == pages_now:
        return
    assert idx == list(range(idx[0], idx[-1] + 1)), 'page lines are not contiguous in install.sql'
    lines[idx[0]:idx[-1] + 1] = want
    open(path, 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))


def main():
    written = [global_page().write()]
    import sys
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))  # -I leaves the script folder off the path
    from gen_apex_squads import squad_pages
    from gen_apex_games import game_pages
    from gen_apex_book import book_pages
    ps = pages() + squad_pages() + game_pages() + book_pages()
    written += [p.write() for p in ps]
    patch_nav()
    patch_install([0] + [p.id for p in ps])
    for w in written:
        print('wrote', w)


if __name__ == '__main__':
    main()
