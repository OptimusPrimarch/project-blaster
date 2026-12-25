-- Rulebook in the app: sections, reader, search and editing (run after 07_game.sql).
-- The text was imported once from the Word file (db/40_rulebook.sql); after that it is edited in the app.
--
-- BODY_MD is Markdown. Table tokens (each on its own line) are drawn live from the rules data
-- so the book never disagrees with the dictionary:
--   {{conditions}}        the conditions table (vw_condition)
--   {{terms:A|B|C}}       a keyword table: each name and its current definition (vw_term)
--   {{armor}}             the armor patterns (vw_armor_v)
--   {{sec:slug}}          inline: "Section 6.3", the section's current number, linked
-- In the text, any UPPERCASE word that is a rules term (ADVANTAGE, TARGETED, SMOKE...) gets a popup.
set define off

declare
  l_n pls_integer;
begin
  select count(*) into l_n from user_tab_columns where table_name = 'VW_BOOK_SECTION' and column_name = 'NUM';
  if l_n = 0 then
    execute immediate 'alter table vw_book_section add (num varchar2(10))';
  end if;
end;
/
comment on column vw_book_section.num is 'Section number as printed (6.2). Free text, so the author decides the numbering.';
comment on column vw_book_section.slug is 'Link name (rulebook?section=cover). Set from the title when the section is created and never changed, so links keep working.';

create or replace package vw_book_api as

  -- Markdown to HTML, with the live tables and term popups.
  function render (p_md in clob) return clob;

  -- The page: contents (no section), a chapter (p_section = any section in it), or search results (p_q).
  procedure print_reader (p_section in varchar2, p_q in varchar2, p_hl in varchar2 default null);

  -- Page 92: every card of the Quick Reference chapter, closed until tapped.
  procedure print_quick_reference;

  function is_editor return varchar2;
  -- 'DRAFT' for admins (they see drafts too), else 'PUBLISHED'. Public so SQL can call it.
  function visible_status return varchar2;
  -- Editing (admins). p_section_id null = new section.
  procedure save_section (p_section_id in out number, p_parent_id in number, p_seq in number, p_num in varchar2,
                          p_title in varchar2, p_body in clob, p_status in varchar2);
  procedure delete_section (p_section_id in number);
  function  chapter_slug (p_section_id in number) return varchar2;

end vw_book_api;
/

create or replace package body vw_book_api as

  type t_map is table of varchar2(60) index by varchar2(60);
  g_terms t_map;   -- UPPERCASE phrase in the text -> term code

  procedure fail (p_msg in varchar2) is
  begin
    raise_application_error(-20300, p_msg);
  end fail;

  function is_editor return varchar2 is
  begin
    return case when apex_authorization.is_authorized('Administration Rights') then 'Y' else 'N' end;
  end is_editor;

  procedure print_clob (p in clob) is
    l_off number := 1;
  begin
    while l_off <= nvl(dbms_lob.getlength(p), 0) loop
      htp.prn(dbms_lob.substr(p, 8000, l_off));
      l_off := l_off + 8000;
    end loop;
  end print_clob;

  function url (p_slug in varchar2, p_hl in varchar2 default null) return varchar2 is
  begin
    return apex_page.get_url(p_page => 90,
             p_items => 'P90_SECTION,P90_Q,P90_HL', p_values => p_slug || ',,' || replace(p_hl, ',', ' '))
        || case when p_slug is not null then '#s-' || p_slug end;
  end url;

  ------------------------------------------------------------------------------
  -- Term popups in running text
  ------------------------------------------------------------------------------
  procedure load_terms is
    l_key varchar2(60);
  begin
    if g_terms.count > 0 then return; end if;
    for r in (select t.code, t.code txt from vw_term t where t.status = 'ACTIVE'
              union all
              select t.code, a.alias_text from vw_term_alias a join vw_term t on t.term_id = a.term_id
               where t.status = 'ACTIVE') loop
      -- "BRUTAL (X)" is written "BRUTAL 2" in the text; "ANTI-(X)" is left to its full forms.
      l_key := trim(replace(r.txt, ' (X)'));
      if regexp_like(l_key, '^[A-Z][A-Z0-9 -]*[A-Z0-9]$') and length(l_key) >= 3 and not g_terms.exists(l_key) then
        g_terms(l_key) := r.code;
      end if;
    end loop;
  end load_terms;

  function link_text (p_text in varchar2) return varchar2 is
    c_word constant varchar2(40) := '[A-Z][A-Z0-9-]*[A-Z0-9]';
    l_out  varchar2(32767);
    l_pos  pls_integer := 1;
    l_at   pls_integer;
    l_word varchar2(200);
    l_try  varchar2(200);
    l_hit  varchar2(200);
    l_pat  varchar2(200);
  begin
    -- Oracle regular expressions have no \b, so word edges are checked by hand.
    loop
      l_at := regexp_instr(p_text, c_word, l_pos);
      exit when l_at = 0;
      l_word := regexp_substr(p_text, c_word, l_at);
      l_hit := null;
      if not (l_at > 1 and regexp_like(substr(p_text, l_at - 1, 1), '[A-Za-z0-9]'))
         and not regexp_like(nvl(substr(p_text, l_at + length(l_word), 1), ' '), '[a-z0-9]') then
        -- Longest match first: up to three UPPERCASE words ("SCATTER TWICE").
        for n in reverse 1 .. 3 loop
          l_pat := c_word;
          for k in 2 .. n loop l_pat := l_pat || ' ' || c_word; end loop;
          l_try := regexp_substr(substr(p_text, l_at, 200), '^' || l_pat);
          if l_try is not null and g_terms.exists(l_try)
             and not regexp_like(nvl(substr(p_text, l_at + length(l_try), 1), ' '), '[A-Za-z0-9]') then
            l_hit := l_try;
            exit;
          end if;
        end loop;
      end if;
      l_out := l_out || substr(p_text, l_pos, l_at - l_pos);
      if l_hit is not null then
        l_out := l_out || '<span class="vw-term vw-term-inline" tabindex="0" data-code="'
              || vw_fmt.esc(g_terms(l_hit)) || '">' || l_hit || '</span>';
        l_pos := l_at + length(l_hit);
      else
        l_out := l_out || l_word;
        l_pos := l_at + length(l_word);
      end if;
    end loop;
    return l_out || substr(p_text, l_pos);
  end link_text;

  -- Walk the HTML: link terms in text, but not inside headings, links, table headers or existing spans.
  function link_terms (p_html in clob) return clob is
    l_out  clob;
    l_pos  pls_integer := 1;
    l_len  pls_integer := dbms_lob.getlength(p_html);
    l_lt   pls_integer;
    l_gt   pls_integer;
    l_tag  varchar2(4000);
    l_name varchar2(20);
    l_skip pls_integer := 0;
  begin
    load_terms;
    dbms_lob.createtemporary(l_out, true);
    while l_pos <= l_len loop
      l_lt := dbms_lob.instr(p_html, '<', l_pos);
      if l_lt = 0 then l_lt := l_len + 1; end if;
      if l_lt > l_pos then
        declare
          l_txt varchar2(32767) := dbms_lob.substr(p_html, least(l_lt - l_pos, 32000), l_pos);
        begin
          if l_lt - l_pos > 32000 then l_lt := l_pos + 32000; end if;
          dbms_lob.append(l_out, case when l_skip = 0 then link_text(l_txt) else l_txt end);
        end;
      end if;
      exit when l_lt > l_len;
      l_gt := dbms_lob.instr(p_html, '>', l_lt);
      if l_gt = 0 then l_gt := l_len; end if;
      l_tag := dbms_lob.substr(p_html, l_gt - l_lt + 1, l_lt);
      l_name := lower(regexp_substr(l_tag, '^</?([a-zA-Z0-9]+)', 1, 1, null, 1));
      if l_name in ('h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'a', 'th', 'span', 'code') then
        if substr(l_tag, 2, 1) = '/' then l_skip := greatest(l_skip - 1, 0);
        elsif substr(l_tag, -2) <> '/>' then l_skip := l_skip + 1; end if;
      end if;
      dbms_lob.append(l_out, l_tag);
      l_pos := l_gt + 1;
    end loop;
    return l_out;
  end link_terms;

  ------------------------------------------------------------------------------
  -- Live tables
  ------------------------------------------------------------------------------
  function resolve (p_name in varchar2) return number is
    l_name varchar2(200) := trim(replace(replace(p_name, '"'), chr(8221)));
    l_id   number;
  begin
    l_id := vw_catalog.resolve_term_id(l_name);
    if l_id is null then l_id := vw_catalog.resolve_term_id(l_name || ' (X)'); end if;
    if l_id is null then l_id := vw_catalog.resolve_term_id(trim(replace(l_name, '(X)'))); end if;
    return l_id;
  end resolve;

  function conditions_table return clob is
    l clob;
  begin
    l := '<div class="vw-book-table"><table><thead><tr><th>Condition</th><th>Applied by</th><th>Effect</th><th>Removed by</th></tr></thead><tbody>';
    for c in (select t.code, c.applied_by, dbms_lob.substr(t.definition, 4000, 1) def, c.removed_by
                from vw_condition c join vw_term t on t.term_id = c.term_id
               where t.status = 'ACTIVE' order by c.sort_order) loop
      l := l || ('<tr><td>' || vw_fmt.chip(c.code) || '</td><td>' || vw_fmt.esc(c.applied_by) || '</td><td>'
             || vw_fmt.esc(c.def) || '</td><td>' || vw_fmt.esc(c.removed_by) || '</td></tr>');
    end loop;
    return l || ('</tbody></table></div>');
  end conditions_table;

  function terms_table (p_list in varchar2) return clob is
    l    clob;
    l_id number;
    t    vw_term%rowtype;
  begin
    l := '<div class="vw-book-table"><table><thead><tr><th>Keyword</th><th>Effect</th></tr></thead><tbody>';
    for r in (select column_value name from table(apex_string.split(p_list, '|')) where trim(column_value) is not null) loop
      l_id := resolve(r.name);
      if l_id is not null then
        select * into t from vw_term where term_id = l_id;
        l := l || ('<tr><td>' || vw_fmt.chip(t.code, trim(replace(r.name, chr(8221), '"'))) || '</td><td>'
               || vw_fmt.esc(dbms_lob.substr(t.definition, 4000, 1)) || '</td></tr>');
      else
        l := l || ('<tr><td>' || vw_fmt.esc(r.name) || '</td><td><em>Not in the rules dictionary yet.</em></td></tr>');
      end if;
    end loop;
    return l || ('</tbody></table></div>');
  end terms_table;

  function armor_table return clob is
    l clob;
  begin
    l := '<div class="vw-book-table"><table><thead><tr><th>Armor</th><th>SPD</th><th>BOD</th><th>MND</th><th>WIL</th><th>SIG</th><th>ARM</th>'
      || '<th>Wounds (added to class)</th><th>Traits</th></tr></thead><tbody>';
    for a in (select name, spd, bod, mnd, wil, sig, arm, wounds_mod, traits_html from vw_armor_v order by arm, name) loop
      l := l || ('<tr><td><b>' || vw_fmt.esc(a.name) || '</b></td><td>' || a.spd || '"</td><td>' || a.bod || '</td><td>'
             || a.mnd || '</td><td>' || a.wil || '</td><td>' || a.sig || '</td><td>'
             || a.arm || '</td><td>' || a.wounds_mod || '</td><td>' || a.traits_html || '</td></tr>');
    end loop;
    return l || ('</tbody></table></div>');
  end armor_table;

  -- {{sec:slug}} in running text: the section's current number, so references never go stale.
  function sec_label (p_slug in varchar2) return varchar2 is
    l_num   vw_book_section.num%type;
    l_title vw_book_section.title%type;
  begin
    select num, title into l_num, l_title from vw_book_section where slug = p_slug;
    return case when l_num is not null then 'Section ' || l_num else l_title end;
  exception when no_data_found then
    return null;
  end sec_label;

  function sec_refs_plain (p_text in varchar2) return varchar2 is
    l_out  varchar2(32767) := p_text;
    l_slug varchar2(100);
  begin
    loop
      l_slug := regexp_substr(l_out, '\{\{sec:([a-z0-9-]+)\}\}', 1, 1, null, 1);
      exit when l_slug is null;
      l_out := replace(l_out, '{{sec:' || l_slug || '}}', nvl(sec_label(l_slug), '?'));
    end loop;
    return l_out;
  end sec_refs_plain;

  function render (p_md in clob) return clob is
    l_html clob;
    l_tok  varchar2(4000);
    l_at   pls_integer;
    l_end  pls_integer;
    l_live clob;
    l_lbl  varchar2(300);
  begin
    if p_md is null then return null; end if;
    l_html := apex_markdown.to_html(p_md);
    -- Inline section references first, so a paragraph that starts with one is not taken for a table token.
    loop
      l_at := dbms_lob.instr(l_html, '{{sec:');
      exit when l_at = 0;
      l_end := dbms_lob.instr(l_html, '}}', l_at);
      exit when l_end = 0;
      l_tok := dbms_lob.substr(l_html, l_end - l_at - 6, l_at + 6);
      l_lbl := sec_label(l_tok);
      l_live := case when l_lbl is null then to_clob('<em>Unknown section ' || vw_fmt.esc(l_tok) || '</em>')
                     else to_clob('<a class="vw-sec-ref" href="' || apex_escape.html_attribute(url(l_tok)) || '">'
                                  || vw_fmt.esc(l_lbl) || '</a>') end;
      l_html := dbms_lob.substr(l_html, l_at - 1, 1)
             || l_live
             || case when l_end + 2 <= dbms_lob.getlength(l_html)
                     then dbms_lob.substr(l_html, dbms_lob.getlength(l_html) - (l_end + 2) + 1, l_end + 2) end;
    end loop;
    -- Tokens come out of Markdown as <p>{{...}}</p>.
    loop
      l_at := dbms_lob.instr(l_html, '<p>{{');
      exit when l_at = 0;
      l_end := dbms_lob.instr(l_html, '}}</p>', l_at);
      exit when l_end = 0;
      l_tok := dbms_lob.substr(l_html, l_end - l_at - 5, l_at + 5);
      l_tok := replace(replace(replace(l_tok, '&quot;', '"'), '&amp;', '&'), '&#x2F;', '/');
      l_live := case
        when l_tok = 'conditions' then conditions_table
        when l_tok = 'armor' then armor_table
        when l_tok like 'terms:%' then terms_table(substr(l_tok, 7))
        else to_clob('<p><em>Unknown table {{' || vw_fmt.esc(l_tok) || '}}</em></p>') end;
      l_html := dbms_lob.substr(l_html, l_at - 1, 1)
             || l_live
             || case when l_end + 6 <= dbms_lob.getlength(l_html)
                     then dbms_lob.substr(l_html, dbms_lob.getlength(l_html) - (l_end + 6) + 1, l_end + 6) end;
    end loop;
    -- Plain Markdown tables scroll sideways on phones, like the live ones.
    l_html := replace(replace(l_html, '<table>', '<div class="vw-book-table"><table>'), '</table>', '</table></div>');
    l_html := replace(l_html, '<div class="vw-book-table"><div class="vw-book-table">', '<div class="vw-book-table">');
    l_html := replace(l_html, '</table></div></div>', '</table></div>');
    return link_terms(l_html);
  end render;

  ------------------------------------------------------------------------------
  -- Reader
  ------------------------------------------------------------------------------
  function chapter_slug (p_section_id in number) return varchar2 is
    l varchar2(80);
  begin
    select slug into l from vw_book_section where parent_id is null
     start with section_id = p_section_id connect by prior parent_id = section_id;
    return l;
  exception when no_data_found then return null;
  end chapter_slug;

  function visible_status return varchar2 is
  begin
    return case when is_editor = 'Y' then 'DRAFT' else 'PUBLISHED' end;
  end visible_status;

  function label (p_num varchar2, p_title varchar2) return varchar2 is
  begin
    return case when p_num is not null then '<span class="vw-num-label">' || vw_fmt.esc(p_num) || '</span> ' end
        || vw_fmt.esc(p_title);
  end label;

  function updated_badge (p_created timestamp, p_updated timestamp) return varchar2 is
  begin
    if p_updated > p_created + interval '10' minute and p_updated > systimestamp - interval '30' day then
      return ' <span class="vw-upd" title="Changed in the last 30 days">Updated ' || to_char(p_updated, 'DD Mon') || '</span>';
    end if;
    return null;
  end updated_badge;

  procedure print_search_box (p_q in varchar2) is
  begin
    -- Not a <form>: the APEX page is already one form, and browsers drop a form inside a form.
    -- vw-book.js sends the words to data-url (vwq0 is replaced by them). ?p90_q=... works as a link too.
    htp.p('<div class="vw-book-search" role="search" data-url="'
       || apex_escape.html_attribute(apex_page.get_url(p_page => 90, p_items => 'P90_Q', p_values => 'vwq0')) || '">'
       || '<input type="search" class="vw-book-q" value="' || apex_escape.html_attribute(p_q)
       || '" placeholder="Search the rules" aria-label="Search the rules" enterkeyhint="search">'
       || '<button type="button" class="t-Button t-Button--small vw-book-go">Search</button></div>');
  end print_search_box;

  procedure print_contents (p_current in varchar2) is
    l_open boolean := false;
  begin
    htp.p('<ol class="vw-toc">');
    for r in (select s.section_id, s.slug, s.num, s.title, s.status, level lvl,
                     connect_by_root s.slug chapter
                from vw_book_section s
               where s.status in ('PUBLISHED', visible_status) and level <= 2
               start with s.parent_id is null
             connect by prior s.section_id = s.parent_id
               order siblings by s.seq, s.section_id) loop
      if r.lvl = 1 then
        if l_open then htp.p('</ol></li>'); l_open := false; end if;
        htp.p('<li' || case when r.slug = p_current then ' class="is-current"' end || '><a href="'
           || apex_escape.html_attribute(apex_page.get_url(p_page => 90, p_items => 'P90_SECTION', p_values => r.slug))
           || '"' || case when r.slug = p_current then ' aria-current="page"' end || '>' || label(r.num, r.title)
           || case when r.status = 'DRAFT' then ' <span class="vw-draft">Draft</span>' end || '</a>');
        if p_current is null or r.slug = p_current then
          htp.p('<ol>'); l_open := true;
        else
          htp.p('</li>');
        end if;
      elsif l_open then
        htp.p('<li><a href="' || apex_escape.html_attribute(url(r.slug)) || '">' || label(r.num, r.title) || '</a></li>');
      end if;
    end loop;
    if l_open then htp.p('</ol></li>'); end if;
    htp.p('</ol>');
  end print_contents;

  procedure print_landing is
    l_n number := 0;
  begin
    print_search_box(null);
    for r in (select s.slug, s.num, s.title, s.updated_at
                from vw_book_section s
               where s.status = 'PUBLISHED' and s.updated_at > s.created_at + interval '10' minute
                 and s.updated_at > systimestamp - interval '30' day
               order by s.updated_at desc fetch first 8 rows only) loop
      if l_n = 0 then htp.p('<section class="vw-book-news"><h2>Recently updated</h2><ul>'); end if;
      l_n := l_n + 1;
      htp.p('<li><a href="' || apex_escape.html_attribute(url(r.slug)) || '">' || label(r.num, r.title) || '</a> '
         || '<span class="vw-sub">' || to_char(r.updated_at, 'DD Mon') || '</span></li>');
    end loop;
    if l_n > 0 then htp.p('</ul></section>'); end if;
    htp.p('<nav class="vw-book-contents" aria-label="Contents"><h2>Contents</h2>');
    print_contents(null);
    htp.p('</nav>');
  end print_landing;

  procedure print_chapter (p_chapter in varchar2, p_hl in varchar2) is
    l_prev varchar2(80);  l_prev_t varchar2(250);
    l_next varchar2(80);  l_next_t varchar2(250);
    l_edit boolean := is_editor = 'Y';
    l_root number;
  begin
    select section_id into l_root from vw_book_section where slug = p_chapter;
    htp.p('<div class="vw-book" data-hl="' || apex_escape.html_attribute(p_hl) || '">');
    htp.p('<details class="vw-book-toc"><summary>Contents</summary>');
    print_search_box(null);
    print_contents(p_chapter);
    htp.p('</details><article class="vw-book-main">');
    for r in (select s.*, level lvl from vw_book_section s
               where s.status in ('PUBLISHED', visible_status)
               start with s.section_id = l_root
             connect by prior s.section_id = s.parent_id
               order siblings by s.seq, s.section_id) loop
      htp.p('<section id="s-' || r.slug || '" class="vw-sec vw-sec-' || r.lvl || '">'
         || '<h' || (r.lvl + 1) || '>' || label(r.num, r.title)
         || case when r.status = 'DRAFT' then ' <span class="vw-draft">Draft</span>' end
         || updated_badge(r.created_at, r.updated_at)
         || '<button type="button" class="vw-link" data-slug="' || r.slug || '" title="Copy a link to this section" aria-label="Copy a link to this section">'
         || '<span class="fa fa-link" aria-hidden="true"></span></button>'
         || case when l_edit then '<a class="vw-edit-sec" href="' || apex_escape.html_attribute(
                 apex_page.get_url(p_page => 91, p_clear_cache => '91', p_items => 'P91_SECTION_ID', p_values => r.section_id))
                 || '">Edit</a>' end
         || '</h' || (r.lvl + 1) || '>');
      print_clob(render(r.body_md));
      htp.p('</section>');
    end loop;
    if l_edit then
      htp.p('<p class="vw-noprint"><a class="t-Button t-Button--small" href="' || apex_escape.html_attribute(
         apex_page.get_url(p_page => 91, p_clear_cache => '91', p_items => 'P91_PARENT_ID', p_values => l_root))
         || '">Add a section to this chapter</a></p>');
    end if;

    -- Previous and next chapter.
    for c in (select slug, prev_slug, prev_t, next_slug, next_t from (
                select slug,
                       lag(slug) over (order by seq, section_id) prev_slug,
                       lag(trim(num || ' ' || title)) over (order by seq, section_id) prev_t,
                       lead(slug) over (order by seq, section_id) next_slug,
                       lead(trim(num || ' ' || title)) over (order by seq, section_id) next_t
                  from vw_book_section
                 where parent_id is null and status in ('PUBLISHED', visible_status))
               where slug = p_chapter) loop
      l_prev := c.prev_slug; l_prev_t := c.prev_t; l_next := c.next_slug; l_next_t := c.next_t;
    end loop;
    htp.p('<nav class="vw-book-pager" aria-label="Chapters">');
    if l_prev is not null then
      htp.p('<a class="vw-prev" href="' || apex_escape.html_attribute(apex_page.get_url(p_page => 90, p_items => 'P90_SECTION', p_values => l_prev))
         || '"><span class="vw-sub">Previous</span>' || vw_fmt.esc(trim(l_prev_t)) || '</a>');
    end if;
    if l_next is not null then
      htp.p('<a class="vw-next" href="' || apex_escape.html_attribute(apex_page.get_url(p_page => 90, p_items => 'P90_SECTION', p_values => l_next))
         || '"><span class="vw-sub">Next</span>' || vw_fmt.esc(trim(l_next_t)) || '</a>');
    end if;
    htp.p('</nav></article></div>');
  end print_chapter;

  function plain (p_md in clob) return varchar2 is
  begin
    return regexp_replace(regexp_replace(sec_refs_plain(dbms_lob.substr(p_md, 8000, 1)), '\{\{[^}]*\}\}|[*#>|`]|^- |^1\. |-{3,}', ' ', 1, 0, 'm'), '\s+', ' ');
  end plain;

  function highlight (p_text in varchar2, p_q in varchar2) return varchar2 is
    l_out varchar2(32767);
    l_pos pls_integer := 1;
    l_at  pls_integer;
  begin
    loop
      l_at := instr(upper(p_text), upper(p_q), l_pos);
      exit when l_at = 0;
      l_out := l_out || vw_fmt.esc(substr(p_text, l_pos, l_at - l_pos)) || '<mark>' || vw_fmt.esc(substr(p_text, l_at, length(p_q))) || '</mark>';
      l_pos := l_at + length(p_q);
    end loop;
    return l_out || vw_fmt.esc(substr(p_text, l_pos));
  end highlight;

  procedure print_search (p_q in varchar2) is
    l_q    varchar2(100) := trim(substr(p_q, 1, 100));
    l_n    number := 0;
    l_txt  varchar2(8000);
    l_at   pls_integer;
    l_from pls_integer;
  begin
    print_search_box(l_q);
    htp.p('<p><a href="' || apex_escape.html_attribute(apex_page.get_url(p_page => 90)) || '">Back to the contents</a></p>');
    if length(l_q) < 2 then
      htp.p('<p class="vw-hint">Type at least two letters.</p>');
      return;
    end if;
    -- Rules dictionary first: a quick answer for a keyword.
    for t in (select code from vw_term where status = 'ACTIVE' and instr(upper(code), upper(l_q)) > 0
               order by case when upper(code) like upper(l_q) || '%' then 0 else 1 end, code fetch first 12 rows only) loop
      if l_n = 0 then htp.p('<h2 class="vw-h">Rules terms</h2><p class="vw-chips">'); end if;
      l_n := l_n + 1;
      htp.p(vw_fmt.chip(t.code));
    end loop;
    if l_n > 0 then htp.p('</p><p class="vw-hint">Tap a term for its rule.</p>'); end if;
    l_n := 0;
    for s in (select x.* from (
                select s.slug, s.num, s.title, s.body_md, level lvl, rownum ord
                  from vw_book_section s
                 where s.status in ('PUBLISHED', visible_status)
                 start with s.parent_id is null
               connect by prior s.section_id = s.parent_id
                 order siblings by s.seq, s.section_id) x
               where instr(upper(x.title), upper(l_q)) > 0 or dbms_lob.instr(upper(x.body_md), upper(l_q)) > 0
               order by x.ord) loop
      if l_n = 0 then htp.p('<h2 class="vw-h">In the rulebook</h2><ol class="vw-results">'); end if;
      l_n := l_n + 1;
      l_txt := plain(s.body_md);
      l_at := instr(upper(l_txt), upper(l_q));
      l_from := greatest(l_at - 90, 1);
      htp.p('<li><a href="' || apex_escape.html_attribute(url(s.slug, l_q)) || '">' || label(s.num, s.title) || '</a>'
         || case when l_at > 0 then '<p>' || case when l_from > 1 then '&hellip;' end
                 || highlight(substr(l_txt, l_from, 220), l_q) || '&hellip;</p>' end || '</li>');
    end loop;
    if l_n > 0 then
      htp.p('</ol>');
    else
      htp.p('<p class="vw-hint">Nothing in the rulebook matches "' || vw_fmt.esc(l_q) || '".</p>');
    end if;
  end print_search;

  procedure print_reader (p_section in varchar2, p_q in varchar2, p_hl in varchar2 default null) is
    l_id number;
  begin
    if trim(p_q) is not null then
      print_search(p_q);
      return;
    end if;
    if p_section is not null then
      select max(section_id) into l_id from vw_book_section
       where slug = lower(p_section) and status in ('PUBLISHED', visible_status);
    end if;
    if l_id is null then
      if p_section is not null then
        htp.p('<p class="vw-hint">That section was not found. It may have been renamed or removed.</p>');
      end if;
      print_landing;
    else
      print_chapter(chapter_slug(l_id), p_hl);
    end if;
  end print_reader;

  procedure print_quick_reference is
    l_edit boolean := is_editor = 'Y';
    l_n    number := 0;
  begin
    for r in (select s.section_id, s.slug, s.title, s.status, s.body_md, level lvl
                from vw_book_section s
               where s.status in ('PUBLISHED', visible_status) and level <= 2
               start with s.slug = 'quick-reference'
             connect by prior s.section_id = s.parent_id
               order siblings by s.seq, s.section_id) loop
      if r.lvl = 1 then
        htp.p('<div class="vw-qr-intro">');
        print_clob(render(r.body_md));
        htp.p('</div><p class="vw-qr-bar"><button type="button" class="t-Button t-Button--small vw-qr-all">Open all</button></p><div class="vw-qr">');
        l_n := 1;
      else
        htp.p('<details class="vw-qr-card" id="' || r.slug || '"><summary>' || vw_fmt.esc(r.title)
           || case when r.status = 'DRAFT' then ' <span class="vw-draft">Draft</span>' end || '</summary><div class="vw-qr-body">');
        print_clob(render(r.body_md));
        if l_edit then
          htp.p('<p><a class="vw-qr-edit" href="' || apex_escape.html_attribute(
             apex_page.get_url(p_page => 91, p_clear_cache => '91', p_items => 'P91_SECTION_ID', p_values => r.section_id))
             || '">Edit this card</a></p>');
        end if;
        htp.p('</div></details>');
      end if;
    end loop;
    if l_n = 1 then
      htp.p('</div>');
    else
      htp.p('<p class="vw-hint">The Quick Reference chapter is not published.</p>');
    end if;
  end print_quick_reference;

  ------------------------------------------------------------------------------
  -- Editing
  ------------------------------------------------------------------------------
  procedure save_section (p_section_id in out number, p_parent_id in number, p_seq in number, p_num in varchar2,
                          p_title in varchar2, p_body in clob, p_status in varchar2) is
    l_slug varchar2(80);
    l_base varchar2(80);
    l_n    number;
  begin
    if is_editor = 'N' then fail('Only admins can edit the rulebook.'); end if;
    if trim(p_title) is null then fail('A section needs a title.'); end if;
    if p_section_id is not null and p_parent_id is not null then
      -- A section can't be moved under itself.
      select count(*) into l_n from vw_book_section
       where section_id = p_parent_id start with section_id = p_section_id connect by prior section_id = parent_id;
      if l_n > 0 then fail('A section can''t go inside itself.'); end if;
    end if;
    if p_section_id is null then
      l_base := substr(trim(both '-' from regexp_replace(lower(regexp_replace(p_title, '\(.*?\)|\[.*?\]')), '[^a-z0-9]+', '-')), 1, 70);
      l_slug := l_base;
      for i in 2 .. 99 loop
        select count(*) into l_n from vw_book_section where slug = l_slug;
        exit when l_n = 0;
        l_slug := l_base || '-' || i;
      end loop;
      insert into vw_book_section (parent_id, seq, num, slug, title, body_md, status)
      values (p_parent_id, nvl(p_seq, 10), trim(p_num), l_slug, trim(p_title), p_body, nvl(p_status, 'DRAFT'))
      returning section_id into p_section_id;
    else
      update vw_book_section
         set parent_id = p_parent_id, seq = nvl(p_seq, seq), num = trim(p_num), title = trim(p_title),
             body_md = p_body, status = nvl(p_status, status)
       where section_id = p_section_id;
    end if;
  end save_section;

  procedure delete_section (p_section_id in number) is
    l_n number;
  begin
    if is_editor = 'N' then fail('Only admins can edit the rulebook.'); end if;
    select count(*) into l_n from vw_book_section where parent_id = p_section_id;
    if l_n > 0 then fail('Move or delete the sections inside it first.'); end if;
    update vw_term set section_id = null where section_id = p_section_id;
    delete from vw_book_section where section_id = p_section_id;
  end delete_section;

end vw_book_api;
/
