-- Counts main-text words (excluding references and the word-count line itself)
-- and reference words. Works in both Quarto 1 (Pandoc) and Quarto 2 (q2).
local stringify = pandoc.utils.stringify

local function is_quarto_xref(id)
  return id:match("^fig%-")
    or id:match("^tbl%-")
    or id:match("^sec%-")
    or id:match("^eq%-")
    or id:match("^lst%-")
end

-- Helper to check if a word is punctuation-only (except '&')
local function is_punctuation(text)
  if text == "&" then
    return false
  end
  return text:match("^[%p%s]+$") ~= nil
end

function Pandoc(doc)
  -- 1. Build a processed copy (run citeproc in Q1 where pandoc.utils.citeproc exists;
  --    in Q2, walk the document directly).
  local processed
  if pandoc.utils.citeproc then
    local dummy = pandoc.Pandoc(doc.blocks, doc.meta)
    dummy = dummy:walk({
      Cite = function(el)
        local citations = {}
        for _, citation in ipairs(el.citations) do
          if not is_quarto_xref(citation.id) then
            table.insert(citations, citation)
          end
        end
        if #citations == 0 then
          return pandoc.Span({})
        end
        el.citations = citations
        return el
      end
    })
    processed = pandoc.utils.citeproc(dummy)
  else
    processed = pandoc.Pandoc(doc.blocks, doc.meta)
  end

  -- 2. Count words in the processed blocks
  local total_refs = 0
  local body = processed:walk({
    Div = function(div)
      if div.identifier == "refs" then
        div:walk({
          Str = function(el)
            if not is_punctuation(el.text) then
              total_refs = total_refs + 1
            end
          end
        })
        return {} -- remove refs before the main-text count
      end
    end
  })

  local total_main = 0
  local dummy_blocks = pandoc.Pandoc(body.blocks, {})
  dummy_blocks:walk({
    Para = function(p)
      local s = stringify(p)
      if s:find("WC_TOTAL") or s:find("WC_MAIN") or s:find("WC_REFS") or s:find("WC_REM") then
        return {} -- skip counting the placeholder paragraph
      end
    end,
    Plain = function(p)
      local s = stringify(p)
      if s:find("WC_TOTAL") or s:find("WC_MAIN") or s:find("WC_REFS") or s:find("WC_REM") then
        return {} -- skip counting the placeholder plain block
      end
    end,
    Str = function(el)
      if not is_punctuation(el.text) then
        total_main = total_main + 1
      end
    end
  })

  local total = total_main + total_refs
  local limit = tonumber(doc.meta["wordcount-limit"] and stringify(doc.meta["wordcount-limit"]) or "")
  local remaining = limit and tostring(limit - total) or "n/a"

  -- 3. Replace placeholders in the ORIGINAL document 'doc'
  local final_doc = doc:walk({
    Str = function(el)
      local t = el.text
      if t:find("WC_TOTAL") or t:find("WC_MAIN") or t:find("WC_REFS") or t:find("WC_REM") then
        t = t:gsub("WC_TOTAL", tostring(total))
        t = t:gsub("WC_MAIN", tostring(total_main))
        t = t:gsub("WC_REFS", tostring(total_refs))
        t = t:gsub("WC_REM", remaining)
        return pandoc.Str(t)
      end
    end
  })

  return final_doc
end
