--------------------------------------------------------------------------------
-- Voidwatch: reference data that isn't in the sheet
-- (attributes, game settings, loadout slots, spawn cluster rules)
--------------------------------------------------------------------------------
begin
  vw_audit.set_logging(false);   -- initial load: don't fill the change log

  insert into vw_attribute (attribute_code, name, higher_is_better, sort_order) values ('SPD', 'SPEED',         'Y', 10);
  insert into vw_attribute (attribute_code, name, higher_is_better, sort_order) values ('BOD', 'BODY',          'Y', 20);
  insert into vw_attribute (attribute_code, name, higher_is_better, sort_order) values ('MND', 'MIND',          'Y', 30);
  insert into vw_attribute (attribute_code, name, higher_is_better, sort_order) values ('WIL', 'WILL',          'Y', 40);
  insert into vw_attribute (attribute_code, name, higher_is_better, sort_order) values ('SIG', 'SIGNATURE',     'N', 50);
  insert into vw_attribute (attribute_code, name, higher_is_better, sort_order) values ('ARM', 'ARMOR',         'Y', 60);
  insert into vw_attribute (attribute_code, name, higher_is_better, sort_order) values ('WND', 'WOUNDS',        'Y', 70);
  insert into vw_attribute (attribute_code, name, higher_is_better, sort_order) values ('AP',  'ACTION POINTS', 'Y', 80);

  insert into vw_setting (code, num_value, description) values ('KNIGHT_AP',              3, 'Action points for every knight.');
  insert into vw_setting (code, num_value, description) values ('UNIT_DEFAULT_AP',        2, 'Action points for a threat unit with no AP set.');
  insert into vw_setting (code, num_value, description) values ('ELITE_THREAT_COST',      5, 'Threat cost at which a unit is elite (3 AP by default).');
  insert into vw_setting (code, num_value, description) values ('SQUAD_MIN_KNIGHTS',      2, 'Fewest knights in a squad.');
  insert into vw_setting (code, num_value, description) values ('SQUAD_MAX_KNIGHTS',     12, 'Most knights in a squad.');
  insert into vw_setting (code, num_value, description) values ('THREAT_PER_KNIGHT',      4, 'Suggested threat budget per knight on the table (PT#1 baseline).');
  insert into vw_setting (code, num_value, description) values ('KNIGHT_OVERWATCH_TOKENS', 2, 'OVERWATCH tokens a knight gains from the OVERWATCH action.');
  insert into vw_setting (code, num_value, description) values ('UNIT_OVERWATCH_TOKENS',  1, 'OVERWATCH tokens any other model gains from the OVERWATCH action.');
  insert into vw_setting (code, num_value, description) values ('FREE_WEAPON_SWAPS',      1, 'Weapon swaps per game that cost nothing; later swaps cost an action (cost TBD).');
  insert into vw_setting (code, num_value, description) values ('COMBO_WEAPONS_PER_SLOT', 2, 'How many COMBO weapons can share one weapon slot.');

  insert into vw_loadout_slot (slot_code, name, min_count, max_count, sort_order) values ('PRIMARY',   'Primary weapon',   0, 1, 10);
  insert into vw_loadout_slot (slot_code, name, min_count, max_count, sort_order) values ('SECONDARY', 'Secondary weapon', 0, 1, 20);
  insert into vw_loadout_slot (slot_code, name, min_count, max_count, sort_order) values ('MELEE',     'Melee weapon',     0, 1, 30);
  insert into vw_loadout_slot (slot_code, name, min_count, max_count, sort_order) values ('EQUIPMENT', 'Equipment',        0, 2, 40);
  insert into vw_loadout_slot (slot_code, name, min_count, max_count, sort_order) values ('ORDER',     'Order',            0, 1, 50);

  -- Same cluster sizes as the Apps Script Spawn page (to be tuned: brainstorm B5).
  insert into vw_spawn_rule (cost_min, cost_max, qty_min, qty_max) values (1, 1,    2, 5);
  insert into vw_spawn_rule (cost_min, cost_max, qty_min, qty_max) values (2, 2,    2, 3);
  insert into vw_spawn_rule (cost_min, cost_max, qty_min, qty_max) values (3, null, 1, 1);

  vw_audit.set_logging(true);
  commit;
end;
/
