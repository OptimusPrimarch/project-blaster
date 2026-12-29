"""Squad builder pages for app 100. Called by tools/gen_apex_pages.py (run that, not this).

  70  My Squads      cards of your squads, New squad button
  71  Squad          one squad, opened by share code (?p71_code=XXXX). Owner edits; others view and copy
  72  Knight         modal dialog: pick class, armor and gear; live preview; save/delete
  74  Squad Details  modal dialog: name and notes (new or rename)

All rules live in the database package vw_squad_api (db/06_squad.sql).
"""
import os

from gen_apex_pages import Page, lit, text_block, ID_BASE, T_REGION_STANDARD, T_REGION_BLANK_NO_GRID, AUTH_ADMIN

T_PAGE_DIALOG = 2103835248774687739
T_REGION_BUTTONS = 2129856781885180476
T_BUTTON_TEXT = 4075790603270660137
T_FIELD_OPTIONAL = 1612549609962752680
T_FIELD_REQUIRED = 1612549789555753698

SRC = os.path.join('apex', 'src')


def src(name):
    s = open(os.path.join(SRC, name), encoding='utf-8').read()
    assert '&' not in s, f'no & in {name} (APEX substitution)'
    return s


class FormPage(Page):
    """A Page with items, buttons, processes and branches."""

    def __init__(self, page_id, name, alias, *, modal=False, protection='C', css=None,
                 js=None, js_onload=None, width=None, **kw):
        super().__init__(page_id, name, alias, **kw)
        self.modal, self.protection, self.css = modal, protection, css
        self.js, self.js_onload, self.width = js, js_onload, width
        self.item_seq = 0

    def page(self):
        a = [f"wwv_flow_imp_page.create_page(\n p_id=>{self.id}", f",p_name=>{lit(self.name)}",
             f",p_alias=>{lit(self.alias)}"]
        if self.modal:
            a.append(",p_page_mode=>'MODAL'")
        a += [f",p_step_title=>{lit(self.title)}", ",p_autocomplete_on_off=>'OFF'"]
        if self.js:
            a.append(f",p_javascript_code=>{text_block(self.js)}")
        if self.js_onload:
            a.append(f",p_javascript_code_onload=>{text_block(self.js_onload)}")
        if self.css:
            a.append(f",p_inline_css=>{text_block(self.css)}")
        a.append(f",p_step_template=>{T_PAGE_DIALOG if self.modal else 4075783602716660119}")
        a.append(",p_page_template_options=>'#DEFAULT#'")
        if self.modal:
            a += [",p_dialog_chained=>'N'", ",p_dialog_resizable=>'Y'"]
            if self.width:
                a.append(f",p_dialog_width=>{lit(self.width)}")
        if self.admin:
            a.append(f",p_required_role=>wwv_flow_imp.id({AUTH_ADMIN})")
        a.append(f",p_protection_level=>{lit(self.protection)}")
        if self.help_text:
            a.append(f",p_help_text=>{lit(self.help_text)}")
        a += [",p_page_component_map=>'17'", ");"]
        self.out.append('\n'.join(a))

    def region(self, name, seq, *, template=T_REGION_STANDARD, point='BODY', html=None,
               plsql=None, new_row=True, span=None, static_id=None, title=None):
        rid = self.nid()
        a = [f"wwv_flow_imp_page.create_page_plug(\n p_id=>wwv_flow_imp.id({rid})",
             f",p_plug_name=>{lit(title or name)}",
             f",p_static_id=>{lit(static_id or name.lower().replace(' ', '-'))}",
             ",p_region_template_options=>'#DEFAULT#'", ",p_escape_on_http_output=>'Y'",
             f",p_plug_template=>{template}", f",p_plug_display_sequence=>{seq}"]
        if not new_row:
            a.append(",p_plug_new_grid_row=>false")
        if span:
            a.append(f",p_plug_grid_column_span=>{span}")
        a += [f",p_plug_display_point=>{lit(point)}", ",p_plug_item_display_point=>'ABOVE'"]
        if plsql:
            a += [f",p_plug_source=>{text_block(plsql)}", ",p_plug_source_type=>'NATIVE_PLSQL'"]
        else:
            if html:
                a.append(f",p_plug_source=>{text_block(html)}")
            a.append(",p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(\n"
                     "  'expand_shortcuts', 'N',\n  'output_as', 'HTML')).to_clob")
        a.append(");")
        self.out.append('\n'.join(a))
        return rid

    def _item(self, region, name, display_as, extra, prompt=None, required=False, attrs=None):
        self.item_seq += 10
        a = [f"wwv_flow_imp_page.create_page_item(\n p_id=>wwv_flow_imp.id({self.nid()})",
             f",p_name=>{lit(name)}", f",p_item_sequence=>{self.item_seq}",
             f",p_item_plug_id=>wwv_flow_imp.id({region})"]
        if prompt:
            a.append(f",p_prompt=>{lit(prompt)}")
        a.append(f",p_display_as=>{lit(display_as)}")
        if required:
            a.append(",p_is_required=>true")
        a += extra
        if prompt:
            a += [f",p_field_template=>{T_FIELD_REQUIRED if required else T_FIELD_OPTIONAL}",
                  ",p_item_template_options=>'#DEFAULT#'"]
        a.append(",p_lov_display_extra=>'NO'")
        if attrs:
            kv = ',\n'.join(f"  {lit(k)}, {lit(v)}" for k, v in attrs)
            a.append(f",p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(\n{kv})).to_clob")
        a.append(");")
        self.out.append('\n'.join(a))

    def hidden(self, region, name, protected=True):
        self._item(region, name, 'NATIVE_HIDDEN', [",p_protection_level=>'S'" if protected else ",p_protection_level=>'N'"],
                   attrs=[('value_protected', 'Y' if protected else 'N')])

    def text(self, region, name, prompt, maxlen=60, required=False, tag_attrs=None, submit_on_enter=False):
        """submit_on_enter: Enter (Go on a phone) submits the page; the request is then the item name."""
        extra = [",p_cSize=>40", f",p_cMaxlength=>{maxlen}"]
        if tag_attrs:
            extra.append(f",p_tag_attributes=>{lit(tag_attrs)}")
        self._item(region, name, 'NATIVE_TEXT_FIELD', extra,
                   prompt, required,
                   [('disabled', 'N'), ('submit_when_enter_pressed', 'Y' if submit_on_enter else 'N'),
                    ('subtype', 'TEXT'), ('trim_spaces', 'BOTH')])

    def textarea(self, region, name, prompt, maxlen=4000, height=4, required=False):
        self._item(region, name, 'NATIVE_TEXTAREA', [",p_cSize=>60", f",p_cMaxlength=>{maxlen}", f",p_cHeight=>{height}"],
                   prompt, required,
                   [('auto_height', 'N'), ('character_counter', 'Y'), ('resizable', 'Y'), ('trim_spaces', 'BOTH')])

    def select(self, region, name, prompt, lov_sql, parents=None, null_text='- None -', required=False,
               when=None):
        """when: a PL/SQL expression; the field shows only when it is true. null_text=None: no empty choice."""
        extra = [f",p_lov=>{text_block(lov_sql)}"]
        if null_text is not None:
            extra += [",p_lov_display_null=>'YES'", f",p_lov_null_text=>{lit(null_text)}"]
        extra.append(",p_cHeight=>1")
        if parents:
            extra += [f",p_lov_cascade_parent_items=>{lit(parents)}",
                      f",p_ajax_items_to_submit=>{lit(parents)}", ",p_ajax_optimize_refresh=>'Y'"]
        if when:
            extra += [f",p_display_when=>{lit(when)}", ",p_display_when2=>'PLSQL'", ",p_display_when_type=>'EXPRESSION'"]
        self._item(region, name, 'NATIVE_SELECT_LIST', extra, prompt, required,
                   [('page_action_on_selection', 'NONE')])

    def button(self, region, name, label, seq, *, action='SUBMIT', position='NEXT', hot=False,
               url=None, confirm=None, danger=False, cond_item=None, cond_value=None, cond_type=None,
               icon=None):
        bid = self.nid()
        a = [f"wwv_flow_imp_page.create_page_button(\n p_id=>wwv_flow_imp.id({bid})",
             f",p_button_sequence=>{seq}", f",p_button_plug_id=>wwv_flow_imp.id({region})",
             f",p_button_name=>{lit(name)}", f",p_static_id=>{lit(name.lower().replace('_', '-'))}",
             ",p_show_as_disabled=>false", f",p_button_action=>{lit(action)}"]
        opts = '#DEFAULT#' + (':t-Button--danger:t-Button--simple' if danger else '') + (':t-Button--iconLeft' if icon else '')
        a += [f",p_button_template_options=>{lit(opts)}", f",p_button_template_id=>{T_BUTTON_TEXT}"]
        if hot:
            a.append(",p_button_is_hot=>'Y'")
        a += [f",p_button_image_alt=>{lit(label)}", f",p_button_position=>{lit(position)}"]
        if icon:
            a.append(f",p_icon_css_classes=>{lit(icon)}")
        if action != 'SUBMIT' or name in ('DELETE', 'DELETE_SQUAD', 'CANCEL'):
            a.append(",p_button_execute_validations=>'N'")
        if confirm:
            a += [f",p_confirm_message=>{lit(confirm)}", ",p_confirm_style=>'danger'"]
        if url:
            a.append(f",p_button_redirect_url=>{lit(url)}")
        if cond_type:
            a.append(f",p_button_condition=>{lit(cond_item)}")
            if cond_value is not None:
                a.append(f",p_button_condition2=>{lit(cond_value)}")
            a.append(f",p_button_condition_type=>{lit(cond_type)}")
        a.append(");")
        self.out.append('\n'.join(a))
        return bid

    def cancel_button(self, region, seq=10):
        bid = self.button(region, 'CANCEL', 'Cancel', seq, action='DEFINED_BY_DA_ACTION', position='PREVIOUS')
        self.out.append(f"""wwv_flow_imp_page.create_component_da_action(
 p_id=>wwv_flow_imp.id({self.nid()})
,p_button_id=>wwv_flow_imp.id({bid})
,p_action_sequence=>10
,p_action=>'NATIVE_DIALOG_CANCEL'
,p_static_id=>'native-dialog-cancel'
,p_stop_execution_on_error=>true
);""")

    def process(self, name, seq, plsql, *, point='AFTER_SUBMIT', when_requests=None, success=None, error_text=True):
        pid = self.nid()
        a = [f"wwv_flow_imp_page.create_page_process(\n p_id=>wwv_flow_imp.id({pid})",
             f",p_process_sequence=>{seq}", f",p_process_point=>{lit(point)}",
             ",p_process_type=>'NATIVE_PLSQL'", f",p_process_name=>{lit(name)}",
             f",p_static_id=>{lit(name.lower().replace(' ', '-'))}",
             f",p_process_sql_clob=>{text_block(plsql)}", ",p_process_clob_language=>'PLSQL'"]
        if error_text:
            a.append(",p_process_error_message=>'#SQLERRM_TEXT#'")
        if point != 'ON_DEMAND':
            a.append(",p_error_display_location=>'INLINE_IN_NOTIFICATION'")
        if when_requests:
            a += [f",p_process_when=>{lit(when_requests)}", ",p_process_when_type=>'REQUEST_IN_CONDITION'"]
        if success:
            a.append(f",p_process_success_message=>{lit(success)}")
        a += [f",p_internal_uid=>{pid}", ");"]
        self.out.append('\n'.join(a))

    def close_dialog(self, seq, when_requests):
        pid = self.nid()
        self.out.append(f"""wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id({pid})
,p_process_sequence=>{seq}
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_CLOSE_WINDOW'
,p_process_name=>'Close Dialog'
,p_static_id=>'close-dialog'
,p_process_when=>{lit(when_requests)}
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_internal_uid=>{pid}
);""")

    def branch(self, seq, url, button_id=None):
        a = [f"wwv_flow_imp_page.create_page_branch(\n p_id=>wwv_flow_imp.id({self.nid()})",
             f",p_branch_action=>{lit(url)}", ",p_branch_point=>'AFTER_PROCESSING'",
             ",p_branch_type=>'REDIRECT_URL'"]
        if button_id:
            a.append(f",p_branch_when_button_id=>wwv_flow_imp.id({button_id})")
        a += [f",p_branch_sequence=>{seq}", ");"]
        self.out.append('\n'.join(a))


# Pick lists for the knight dialog. vw_squad_api.item_ok applies the class and armor rules.
def item_lov(where):
    return f"""
select v.display_name || case when v.traits is not null then ' - ' || v.traits end d, v.item_id r
  from vw_item_v v
 where v.faction_code = 'VOIDWATCH'
   and v.status = 'ACTIVE'
   and {where}
   and vw_squad_api.item_ok(v.item_id, :P72_CLASS_ID, :P72_ARMOR_ID) = 'Y'
 order by v.display_name"""


GEAR_ITEMS = ['P72_PRIMARY_1', 'P72_PRIMARY_2', 'P72_SECONDARY', 'P72_MELEE',
              'P72_EQUIP_1', 'P72_EQUIP_2', 'P72_ORDER']
ALL_ITEMS = ['P72_SQUAD_ID', 'P72_KNIGHT_ID', 'P72_CALLSIGN', 'P72_CLASS_ID', 'P72_ARMOR_ID'] + GEAR_ITEMS
ARGS = ', '.join(':' + i for i in ['P72_CLASS_ID', 'P72_ARMOR_ID'] + GEAR_ITEMS)


def squad_pages():
    css = src('vw-squad.css')
    reload_js = "$(document).on('apexafterclosedialog', function () { location.reload(); });"
    out = []

    # 70 My Squads ------------------------------------------------------------
    p = FormPage(70, 'My Squads', 'SQUADS', title='My Squads', css=css, js_onload=reload_js,
                 help_text='Your squads. Open one to add knights, or start a new one.')
    p.page()
    r = p.region('My Squads', 10, plsql='vw_squad_api.print_my_squads;')
    p.button(r, 'NEW_SQUAD', 'New squad', 10, action='REDIRECT_PAGE', position='NEXT', hot=True,
             icon='fa-plus', url='f?p=&APP_ID.:74:&APP_SESSION.::&DEBUG.:74::')
    out.append(p)

    # 71 Squad -----------------------------------------------------------------
    p = FormPage(71, 'Squad', 'SQUAD', title='Squad', protection='N', css=css,
                 js=src('vw-squad.js'), js_onload=reload_js,
                 help_text='A squad and its knights. Anyone signed in can open a squad from its share link; only the owner can change it.')
    p.page()
    r = p.region('Squad', 10, title='&P71_NAME.', plsql='vw_squad_api.print_squad(:P71_CODE);', static_id='squad')
    p.hidden(r, 'P71_CODE', protected=False)
    p.hidden(r, 'P71_SQUAD_ID')
    p.hidden(r, 'P71_NAME')
    p.hidden(r, 'P71_CAN_EDIT')
    is_owner = dict(cond_item='P71_CAN_EDIT', cond_value='Y', cond_type='VAL_OF_ITEM_IN_COND_EQ_COND2')
    p.button(r, 'ADD_KNIGHT', 'Add knight', 10, action='REDIRECT_PAGE', hot=True, icon='fa-plus',
             url='f?p=&APP_ID.:72:&APP_SESSION.::&DEBUG.:72:P72_SQUAD_ID:&P71_SQUAD_ID.', **is_owner)
    p.button(r, 'EDIT_SQUAD', 'Rename', 20, action='REDIRECT_PAGE', icon='fa-pencil',
             url='f?p=&APP_ID.:74:&APP_SESSION.::&DEBUG.:74:P74_SQUAD_ID:&P71_SQUAD_ID.', **is_owner)
    p.button(r, 'PRINT', 'Print', 25, action='REDIRECT_PAGE', icon='fa-print',
             url='f?p=&APP_ID.:75:&APP_SESSION.::&DEBUG.:75:P75_SQUAD:&P71_CODE.')
    copy = p.button(r, 'COPY', 'Copy to my squads', 30, icon='fa-copy',
                    cond_item='P71_SQUAD_ID', cond_type='ITEM_IS_NOT_NULL')
    p.button(r, 'MY_SQUADS', 'My squads', 10, action='REDIRECT_PAGE', position='PREVIOUS',
             url='f?p=&APP_ID.:70:&APP_SESSION.::&DEBUG.:::')
    delete = p.button(r, 'DELETE_SQUAD', 'Delete squad', 20, position='PREVIOUS', danger=True,
                      confirm='Delete this squad and all its knights?', **is_owner)
    p.process('Load squad', 10, """
:P71_CODE     := upper(trim(:P71_CODE));
:P71_SQUAD_ID := vw_squad_api.squad_id_for(:P71_CODE);
:P71_CAN_EDIT := case when :P71_SQUAD_ID is null then 'N' else vw_squad_api.can_edit(:P71_SQUAD_ID) end;
if :P71_SQUAD_ID is null then
  :P71_NAME := 'Squad not found';
else
  select name into :P71_NAME from vw_squad where squad_id = :P71_SQUAD_ID;
end if;""", point='BEFORE_HEADER', error_text=False)
    p.process('Copy squad', 10, ':P71_CODE := vw_squad_api.copy_squad(:P71_CODE);',
              when_requests='COPY', success='Squad copied to your squads.')
    p.process('Delete squad', 20, 'vw_squad_api.delete_squad(vw_squad_api.squad_id_for(:P71_CODE));',
              when_requests='DELETE_SQUAD', success='Squad deleted.')
    p.branch(10, 'f?p=&APP_ID.:71:&APP_SESSION.::&DEBUG.::P71_CODE:&P71_CODE.&success_msg=#SUCCESS_MSG#', copy)
    p.branch(20, 'f?p=&APP_ID.:70:&APP_SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#', delete)
    out.append(p)

    # 72 Knight dialog -----------------------------------------------------------
    p = FormPage(72, 'Knight', 'KNIGHT', title='Knight', modal=True, width='1100', css=css,
                 js=src('vw-knight.js'), js_onload='vwKnight.init();',
                 help_text='Pick a class first: armor and gear lists only show what that class (and armor) can take. The preview shows the knight and any build problems.')
    p.page()
    form = p.region('Loadout', 10, template=T_REGION_BLANK_NO_GRID, span=6, static_id='loadout')
    prev = p.region('Preview', 20, new_row=False, span=6, static_id='preview',
                    html='<div id="vw-preview" aria-live="polite"><p class="vw-hint">Loading preview...</p></div>')
    btns = p.region('Buttons', 30, template=T_REGION_BUTTONS, point='REGION_POSITION_03', static_id='buttons')
    p.hidden(form, 'P72_KNIGHT_ID')
    p.hidden(form, 'P72_SQUAD_ID')
    p.text(form, 'P72_CALLSIGN', 'Callsign', 60, required=True)
    p.select(form, 'P72_CLASS_ID', 'Class',
             'select name d, class_id r from vw_class where status = \'ACTIVE\' order by sort_order, name',
             null_text='- Pick a class -', required=True)
    p.select(form, 'P72_ARMOR_ID', 'Armor', """
select v.name || ' - SPD ' || v.spd || ' BOD ' || v.bod || ' MND ' || v.mnd || ' WIL ' || v.wil
       || ' SIG ' || v.sig || ' ARM ' || v.arm d, v.item_id r
  from vw_armor_v v
  join vw_item i on i.item_id = v.item_id
 where i.status = 'ACTIVE'
   and vw_squad_api.item_ok(v.item_id, :P72_CLASS_ID, null) = 'Y'
 order by v.name""", parents='P72_CLASS_ID', null_text='- Pick armor -', required=True)
    p.select(form, 'P72_PRIMARY_1', 'Primary weapon', item_lov("v.slot_code = 'PRIMARY'"), 'P72_CLASS_ID,P72_ARMOR_ID')
    p.select(form, 'P72_PRIMARY_2', 'Combo partner (COMBO weapons only)',
             item_lov("v.slot_code = 'PRIMARY' and vw_squad_api.has_trait(v.item_id, 'COMBO') = 'Y'\n"
                      "   and vw_squad_api.has_trait(:P72_PRIMARY_1, 'COMBO') = 'Y'\n"
                      "   and v.item_id <> :P72_PRIMARY_1"),
             'P72_CLASS_ID,P72_ARMOR_ID,P72_PRIMARY_1')
    p.select(form, 'P72_SECONDARY', 'Secondary weapon', item_lov("v.slot_code = 'SECONDARY'"), 'P72_CLASS_ID,P72_ARMOR_ID')
    p.select(form, 'P72_MELEE', 'Melee weapon', item_lov("v.slot_code = 'MELEE'"), 'P72_CLASS_ID,P72_ARMOR_ID')
    p.select(form, 'P72_EQUIP_1', 'Equipment', item_lov("v.item_type = 'EQUIPMENT'"), 'P72_CLASS_ID,P72_ARMOR_ID')
    p.select(form, 'P72_EQUIP_2', 'Equipment', item_lov("v.item_type = 'EQUIPMENT'"), 'P72_CLASS_ID,P72_ARMOR_ID')
    p.select(form, 'P72_ORDER', 'Order', item_lov("v.ability_kind = 'ORDER'"), 'P72_CLASS_ID,P72_ARMOR_ID')
    p.cancel_button(btns)
    p.button(btns, 'DELETE', 'Delete', 20, position='PREVIOUS', danger=True,
             confirm='Remove this knight from the squad?',
             cond_item='P72_KNIGHT_ID', cond_type='ITEM_IS_NOT_NULL')
    p.button(btns, 'SAVE', 'Save', 30, hot=True)
    slots = '\n'.join(f"      when '{s}' then :P72_{i} := r.item_id;" for s, i in
                      [('PRIMARY1', 'PRIMARY_1'), ('PRIMARY2', 'PRIMARY_2'), ('SECONDARY1', 'SECONDARY'),
                       ('MELEE1', 'MELEE'), ('EQUIPMENT1', 'EQUIP_1'), ('EQUIPMENT2', 'EQUIP_2'), ('ORDER1', 'ORDER')])
    p.process('Load knight', 10, f"""
if :P72_KNIGHT_ID is not null then
  select squad_id, callsign, class_id, armor_item_id
    into :P72_SQUAD_ID, :P72_CALLSIGN, :P72_CLASS_ID, :P72_ARMOR_ID
    from vw_knight where knight_id = :P72_KNIGHT_ID;
  for r in (select item_id, slot_code || row_number() over (partition by slot_code order by seq, item_id) slot
              from vw_knight_item where knight_id = :P72_KNIGHT_ID) loop
    case r.slot
{slots}
      else null;
    end case;
  end loop;
end if;
if vw_squad_api.can_edit(:P72_SQUAD_ID) = 'N' then
  raise_application_error(-20201, 'Only the squad''s owner can change it.');
end if;""", point='BEFORE_HEADER')
    p.process('Save knight', 10, f"""
declare
  l_id number := :P72_KNIGHT_ID;
begin
  vw_squad_api.save_knight(l_id, :P72_SQUAD_ID, :P72_CALLSIGN, {ARGS});
  :P72_KNIGHT_ID := l_id;
end;""", when_requests='SAVE', success='Knight saved.')
    p.process('Delete knight', 20, 'vw_squad_api.delete_knight(:P72_KNIGHT_ID);', when_requests='DELETE', success='Knight deleted.')
    p.close_dialog(30, 'SAVE,DELETE')
    p.process('PREVIEW', 10, f"""
apex_util.prn(
  vw_squad_api.preview_html({ARGS},
    vw_squad_api.knight_errors(:P72_SQUAD_ID, :P72_KNIGHT_ID, nvl(:P72_CALLSIGN, '-'), :P72_CLASS_ID, :P72_ARMOR_ID,
      {', '.join(':' + i for i in GEAR_ITEMS)})),
  false);""", point='ON_DEMAND', error_text=False)
    out.append(p)

    # 74 Squad details dialog ----------------------------------------------------
    p = FormPage(74, 'Squad Details', 'SQUAD-DETAILS', title='Squad', modal=True, width='600')
    p.page()
    form = p.region('Squad', 10, template=T_REGION_BLANK_NO_GRID, static_id='squad-form')
    btns = p.region('Buttons', 20, template=T_REGION_BUTTONS, point='REGION_POSITION_03', static_id='buttons')
    p.hidden(form, 'P74_SQUAD_ID')
    p.text(form, 'P74_NAME', 'Squad name', 100, required=True)
    p.textarea(form, 'P74_NOTES', 'Notes')
    p.cancel_button(btns)
    p.button(btns, 'SAVE', 'Save', 20, hot=True)
    p.process('Load squad', 10, """
if :P74_SQUAD_ID is not null then
  if vw_squad_api.can_edit(:P74_SQUAD_ID) = 'N' then
    raise_application_error(-20201, 'Only the squad''s owner can change it.');
  end if;
  select name, notes into :P74_NAME, :P74_NOTES from vw_squad where squad_id = :P74_SQUAD_ID;
end if;""", point='BEFORE_HEADER')
    p.process('Save squad', 10, """
if :P74_SQUAD_ID is null then
  :P74_SQUAD_ID := vw_squad_api.create_squad(:P74_NAME, :P74_NOTES);
else
  vw_squad_api.update_squad(:P74_SQUAD_ID, :P74_NAME, :P74_NOTES);
end if;""", when_requests='SAVE', success='Squad saved.')
    p.close_dialog(20, 'SAVE')
    out.append(p)
    return out
