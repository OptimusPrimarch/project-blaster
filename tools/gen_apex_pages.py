#!/usr/bin/env python3
"""Generate the Voidwatch APEX pages into the split SQL export in apex/f100.

Usage:  python3 -I tools/gen_apex_pages.py        (then: tools/apex_app.py import)

Pages are described as data below (mostly Interactive Reports over the VW_*_V
views). The generator writes one page_NNNNN.sql per page, adds the pages to
install.sql and the navigation menu, and writes the global page (page 0) with
the rules-term popup script (apex/src/vw-terms.js/.css).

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

    def ir(self, name, sql, columns, seq=10, sort=None, static_id=None):
        """columns: list of (NAME, label, kind[, html_expression]).
           kind: text | num | html (raw HTML) | hidden | chip (render as a rules-term chip)"""
        rid, wid, rpt = self.nid(), self.nid(), self.nid()
        sid = static_id or re.sub('[^a-z0-9]+', '-', name.lower()).strip('-')
        self.out.append(f"""wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id({rid})
,p_plug_name=>{lit(name)}
,p_static_id=>{lit(sid)}
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>{T_REGION_IR}
,p_plug_display_sequence=>{seq}
,p_plug_item_display_point=>'ABOVE'
,p_query_type=>'SQL'
,p_plug_source=>{text_block(sql)}
,p_plug_source_type=>'NATIVE_IR'
,p_ai_enabled=>false
);
wwv_flow_imp_page.create_worksheet(
 p_id=>wwv_flow_imp.id({wid})
,p_max_row_count_message=>'The maximum row count for this report is #MAX_ROW_COUNT# rows.  Please apply a filter to reduce the number of records in your query.'
,p_no_data_found_message=>'No data found.'
,p_pagination_type=>'ROWS_X_TO_Y'
,p_pagination_display_pos=>'BOTTOM_RIGHT'
,p_report_list_mode=>'TABS'
,p_lazy_loading=>false
,p_show_detail_link=>'N'
,p_download_formats=>'CSV:HTML:XLSX:PDF'
,p_internal_uid=>{wid}
);""")
        visible = []
        for i, col in enumerate(columns):
            cname, label, kind = col[0], col[1], col[2]
            ident = chr(ord('A') + i)
            a = [f"wwv_flow_imp_page.create_worksheet_column(\n p_id=>wwv_flow_imp.id({self.nid()})",
                 f",p_db_column_name=>{lit(cname)}", f",p_display_order=>{i + 1}",
                 f",p_column_identifier=>{lit(ident)}", f",p_column_label=>{lit(label)}",
                 f",p_column_type=>{lit('NUMBER' if kind in ('num', 'hidden_num') else 'STRING')}"]
            if kind in ('hidden', 'hidden_num'):
                a.append(",p_display_text_as=>'HIDDEN_ESCAPE_SC'")
            elif kind == 'html':
                a.append(",p_display_text_as=>'WITHOUT_MODIFICATION'")
            elif kind == 'chip':
                a.append(f",p_column_html_expression=>{lit('<span class=\"vw-term\" tabindex=\"0\" data-code=\"#' + cname + '#\">#' + cname + '#</span>')}")
            if kind == 'num':
                a.append(",p_column_alignment=>'CENTER'")
                a.append(",p_heading_alignment=>'CENTER'")
            else:
                a.append(",p_heading_alignment=>'LEFT'")
            a += [",p_use_as_row_header=>'N'", ");"]
            self.out.append('\n'.join(a))
            if kind not in ('hidden', 'hidden_num'):
                visible.append(cname)
        s = [f"wwv_flow_imp_page.create_worksheet_rpt(\n p_id=>wwv_flow_imp.id({rpt})",
             ",p_application_user=>'APXWS_DEFAULT'", ",p_report_seq=>10",
             f",p_report_alias=>{lit(str(wid))}", ",p_status=>'PUBLIC'", ",p_is_default=>'Y'",
             f",p_report_columns=>{lit(':'.join(visible))}"]
        for k, (c, d) in enumerate(sort or [], 1):
            s += [f",p_sort_column_{k}=>{lit(c)}", f",p_sort_direction_{k}=>{lit(d)}"]
        s.append(");")
        self.out.append('\n'.join(s))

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
    p.static_region('Mobile Menu Fix', f'<style>\n{mobile_css}</style>\n<script>\n{mobile}</script>', 8990)
    p.plsql_region('Rules Term Data', 'vw_fmt.print_terms_js;', 9010)
    return p


def pages():
    out = []

    p = Page(10, 'Rules Dictionary', 'RULES', help_text='Every rules term: traits, keywords, conditions, actions, munition types and core concepts.')
    p.page()
    p.ir('Rules Dictionary', """
select t.term_id,
       t.code,
       initcap(replace(t.term_type, '_', ' ')) term_type,
       dbms_lob.substr(t.definition, 4000, 1) definition,
       (select listagg(a.alias_text, ', ') within group (order by a.alias_text)
          from vw_term_alias a where a.term_id = t.term_id) aliases
  from vw_term t
 where t.status = 'ACTIVE'""",
         [('TERM_ID', 'Id', 'hidden_num'), ('CODE', 'Term', 'chip'), ('TERM_TYPE', 'Type', 'text'),
          ('DEFINITION', 'Definition', 'text'), ('ALIASES', 'Also Called', 'text')],
         sort=[('CODE', 'ASC')])
    out.append(p)

    p = Page(20, 'Threats', 'THREATS', help_text='Threat unit profiles. Hover or tap any trait or keyword for its rule.')
    p.page()
    p.static_region('Print Threats', '<a class="t-Button t-Button--small t-Button--iconLeft" '
                    'href="f?p=&APP_ID.:75:&APP_SESSION.::NO:75:P75_FACTION:ALL">'
                    '<span class="t-Icon fa fa-print" aria-hidden="true"></span>Print threat cards</a>', 5)
    p.ir('Threat Units', """
select unit_id, faction_code faction, name, threat_cost cost,
       spd, bod, mnd, wil, sig, arm, wnd, ap,
       primary_weapon_html primary_weapon, secondary_weapon_html secondary_weapon,
       traits_html traits, keywords_html keywords
  from vw_unit_v
 where status = 'ACTIVE'""",
         [('UNIT_ID', 'Id', 'hidden_num'), ('FACTION', 'Faction', 'hidden'), ('NAME', 'Unit', 'text'),
          ('COST', 'Cost', 'num'), ('SPD', 'SPD', 'num'), ('BOD', 'BOD', 'num'), ('MND', 'MND', 'num'),
          ('WIL', 'WIL', 'num'), ('SIG', 'SIG', 'num'), ('ARM', 'ARM', 'num'), ('WND', 'WND', 'num'),
          ('AP', 'AP', 'num'), ('PRIMARY_WEAPON', 'Primary Weapon', 'html'),
          ('SECONDARY_WEAPON', 'Secondary Weapon', 'html'), ('TRAITS', 'Traits', 'html'),
          ('KEYWORDS', 'Keywords', 'html')],
         sort=[('COST', 'ASC'), ('NAME', 'ASC')])
    out.append(p)

    p = Page(30, 'Armory', 'ARMORY', help_text='Knight weapons, equipment, Orders and munitions, with who may take them.')
    p.page()
    p.ir('Armory', """
select item_id,
       initcap(item_type) item_type,
       display_name name,
       initcap(nvl(slot_code, ability_kind)) slot,
       traits_html traits,
       rules_text,
       munition_types,
       allowed_classes,
       required_armor
  from vw_item_v
 where faction_code = 'VOIDWATCH'
   and item_type <> 'ARMOR'
   and status = 'ACTIVE'""",
         [('ITEM_ID', 'Id', 'hidden_num'), ('NAME', 'Name', 'text'), ('ITEM_TYPE', 'Type', 'text'),
          ('SLOT', 'Slot / Kind', 'text'), ('TRAITS', 'Traits', 'html'), ('RULES_TEXT', 'Rules', 'text'),
          ('MUNITION_TYPES', 'Munition Type', 'text'), ('ALLOWED_CLASSES', 'Classes', 'text'),
          ('REQUIRED_ARMOR', 'Armor', 'text')],
         sort=[('ITEM_TYPE', 'ASC'), ('SLOT', 'ASC'), ('NAME', 'ASC')])
    out.append(p)

    p = Page(40, 'Classes and Armor', 'CLASSES', help_text='Knight classes and armor patterns. Knight wounds = class base wounds + armor wounds modifier.')
    p.page()
    p.ir('Classes', """
select class_id, name, base_wounds, bonus_attribute, traits_html traits, sort_order
  from vw_class_v
 where status = 'ACTIVE'""",
         [('CLASS_ID', 'Id', 'hidden_num'), ('NAME', 'Class', 'text'), ('BASE_WOUNDS', 'Base Wounds', 'num'),
          ('BONUS_ATTRIBUTE', 'Bonus +1', 'text'), ('TRAITS', 'Traits', 'html'), ('SORT_ORDER', 'Order', 'hidden_num')],
         seq=10, sort=[('SORT_ORDER', 'ASC')])
    p.ir('Armor', """
select item_id, name, spd, bod, mnd, wil, sig, arm, wounds_mod, traits_html traits, allowed_classes
  from vw_armor_v""",
         [('ITEM_ID', 'Id', 'hidden_num'), ('NAME', 'Armor', 'text'), ('SPD', 'SPD', 'num'), ('BOD', 'BOD', 'num'),
          ('MND', 'MND', 'num'), ('WIL', 'WIL', 'num'), ('SIG', 'SIG', 'num'), ('ARM', 'ARM', 'num'),
          ('WOUNDS_MOD', 'Wounds +', 'num'), ('TRAITS', 'Traits', 'html'), ('ALLOWED_CLASSES', 'Classes', 'text')],
         seq=20, sort=[('ARM', 'ASC'), ('NAME', 'ASC')])
    out.append(p)

    p = Page(50, 'Powers', 'POWERS', help_text='Channeled powers. STRAIN is the number of successes needed on the Channel roll.')
    p.page()
    p.ir('Powers', """
select power_id, name, strain, decode(sustain, 'Y', 'Yes') sustain, description, access_list
  from vw_power_v
 where status = 'ACTIVE'""",
         [('POWER_ID', 'Id', 'hidden_num'), ('NAME', 'Power', 'text'), ('STRAIN', 'Strain', 'num'),
          ('SUSTAIN', 'Sustain', 'text'), ('DESCRIPTION', 'Effect', 'text'), ('ACCESS_LIST', 'Who Can Channel', 'text')],
         sort=[('NAME', 'ASC')])
    out.append(p)

    p = Page(60, 'Data Health', 'DATA-HEALTH', admin=True, help_text='Things to fix or review in the rules data.')
    p.page()
    p.ir('Data Health', """
select check_code, severity, object_type, object_name, detail
  from vw_data_health_v""",
         [('CHECK_CODE', 'Check', 'text'), ('SEVERITY', 'Severity', 'text'), ('OBJECT_TYPE', 'Type', 'text'),
          ('OBJECT_NAME', 'Name', 'text'), ('DETAIL', 'Detail', 'text')],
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
NAV_SEQ = {70: 5, 80: 6, 85: 7, 86: 8, 90: 9}  # menu order when it differs from page * 10 (play pages first)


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
