-- GitHub from inside the editor, on the `gh` CLI. Issues and pull requests use
-- the snacks GitHub pickers (preview, comment, review, checkout, merge, ...);
-- discussions, notifications and search are small pickers defined here that
-- open the chosen entry in the browser.
local map = vim.keymap.set

map('n', '<leader>oi', function() Snacks.picker.gh_issue() end, { desc = 'List GitHub Issues' })
map('n', '<leader>op', function() Snacks.picker.gh_pr() end, { desc = 'List GitHub PullRequests' })

---Run `gh` and hand the decoded JSON to `on_done` (on the main loop).
---@param args string[]
---@param on_done fun(result: any)
local function gh_json(args, on_done)
  vim.system({ 'gh', unpack(args) }, { text = true }, vim.schedule_wrap(function(res)
    if res.code ~= 0 then
      vim.notify(vim.trim(res.stderr ~= '' and res.stderr or res.stdout), vim.log.levels.ERROR, { title = 'gh' })
      return
    end
    local ok, decoded = pcall(vim.json.decode, res.stdout, { luanil = { object = true, array = true } })
    if not ok then
      vim.notify('could not parse gh output', vim.log.levels.ERROR, { title = 'gh' })
      return
    end
    on_done(decoded)
  end))
end

---@param title string
---@param items { text: string, url: string, preview: { text: string, ft: string } }[]
local function open_picker(title, items)
  if #items == 0 then
    vim.notify('nothing to show', vim.log.levels.INFO, { title = title })
    return
  end
  Snacks.picker.pick({
    title = title,
    items = items,
    format = 'text',
    preview = 'preview',
    confirm = function(picker, item)
      picker:close()
      if item then
        vim.ui.open(item.url)
      end
    end,
  })
end

local function date(iso)
  return iso and iso:sub(1, 10) or ''
end

-- Discussions of the current repository ------------------------------------------
local discussions_query = [[
query($owner: String!, $name: String!) {
  repository(owner: $owner, name: $name) {
    discussions(first: 50, orderBy: { field: UPDATED_AT, direction: DESC }) {
      nodes { number title url updatedAt body author { login } category { name } }
    }
  }
}]]

map('n', '<leader>od', function()
  gh_json({
    'api', 'graphql',
    '-F', 'owner={owner}', '-F', 'name={repo}', -- gh fills these in from the git remote
    '-f', 'query=' .. discussions_query,
  }, function(result)
    local items = {}
    for _, d in ipairs(vim.tbl_get(result, 'data', 'repository', 'discussions', 'nodes') or {}) do
      items[#items + 1] = {
        text = ('#%-5d %s  %s  @%s  %s'):format(
          d.number, date(d.updatedAt), d.category and d.category.name or '', d.author and d.author.login or 'ghost', d.title
        ),
        url = d.url,
        preview = { text = ('# %s\n\n%s'):format(d.title, d.body or ''), ft = 'markdown' },
      }
    end
    open_picker('  Discussions', items)
  end)
end, { desc = 'List GitHub Discussions' })

-- Notifications --------------------------------------------------------------------
-- The API only hands out api.github.com URLs; turn them into ones for a browser.
local function browser_url(n)
  local api_url = n.subject and n.subject.url
  if not api_url then
    return 'https://github.com/' .. n.repository.full_name
  end
  return (api_url:gsub('^https://api%.github%.com/repos/', 'https://github.com/'):gsub('/pulls/', '/pull/'))
end

map('n', '<leader>on', function()
  gh_json({ 'api', 'notifications' }, function(result)
    local items = {}
    for _, n in ipairs(result) do
      items[#items + 1] = {
        text = ('%s %s  %-28s %-12s %s'):format(
          n.unread and '●' or ' ', date(n.updated_at), n.repository.full_name, n.subject.type, n.subject.title
        ),
        url = browser_url(n),
        preview = {
          text = ('# %s\n\n- repository: %s\n- type: %s\n- reason: %s\n- updated: %s'):format(
            n.subject.title, n.repository.full_name, n.subject.type, n.reason, n.updated_at
          ),
          ft = 'markdown',
        },
      }
    end
    open_picker('  Notifications', items)
  end)
end, { desc = 'List GitHub Notifications' })

-- Search issues and pull requests ------------------------------------------------
local function search(query)
  local args = {
    'search', 'issues', '--include-prs', '--limit', '50',
    '--json', 'number,title,url,state,repository,isPullRequest,updatedAt,body',
    '--',
  }
  vim.list_extend(args, vim.split(query, '%s+', { trimempty = true }))
  gh_json(args, function(result)
    local items = {}
    for _, i in ipairs(result) do
      items[#items + 1] = {
        text = ('%s %-6s %s  %s#%d  %s'):format(
          i.isPullRequest and '' or '', i.state, date(i.updatedAt), i.repository.nameWithOwner, i.number, i.title
        ),
        url = i.url,
        preview = { text = ('# %s\n\n%s'):format(i.title, i.body or ''), ft = 'markdown' },
      }
    end
    open_picker('  ' .. query, items)
  end)
end

map('n', '<leader>os', function()
  -- start the query scoped to the current repository, when there is one
  vim.system({ 'gh', 'repo', 'view', '--json', 'nameWithOwner', '-q', '.nameWithOwner' }, { text = true },
    vim.schedule_wrap(function(res)
      local repo = res.code == 0 and vim.trim(res.stdout) or ''
      vim.ui.input({
        prompt = 'Search GitHub',
        default = repo ~= '' and ('repo:' .. repo .. ' ') or '',
      }, function(query)
        if query and vim.trim(query) ~= '' then
          search(query)
        end
      end)
    end))
end, { desc = 'Search GitHub' })
