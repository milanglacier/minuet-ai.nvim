local helpers = require 'tests.helpers'

---Run the Blink source once with a fake backend and return the insert texts.
---@param line string
---@param start_col integer 1-based byte column where Blink's word starts
---@param results string[] completion items returned by the backend
---@return string[]
local function complete(line, start_col, results)
    helpers.setup_root_config {
        provider = 'test',
        provider_options = { test = { name = 'test' } },
        throttle = 0,
        debounce = 0,
        add_single_line_entry = false,
    }
    package.loaded['minuet.backends.test'] = {
        complete = function(_, callback)
            callback(results)
        end,
    }

    local ctx = {
        line = line,
        cursor = { 1, #line },
        bounds = { start_col = start_col },
        trigger = { kind = 'keyword' },
    }
    local response
    require('minuet.blink').new():get_completions(ctx, function(result)
        response = result
    end)

    return vim.tbl_map(function(item)
        return item.insertText
    end, response.items)
end

return {
    {
        name = 'Blink prepends the typed part of the word to each item',
        run = function()
            helpers.expect_equal(complete('local x = obj.pri', 15, { 'nt(x)', 'vate' }), { 'print(x)', 'private' })
            helpers.expect_equal(complete('r', 1, { 'everse_x()' }), { 'reverse_x()' })
        end,
    },
    {
        name = "Blink prepends only the text inside Blink's word range",
        run = function()
            -- Blink does not count leading dashes as part of the word.
            helpers.expect_equal(complete('  --pri', 5, { 'mary-color' }), { 'primary-color' })
            helpers.expect_equal(complete('x = -', 6, { '1' }), { '1' })
            -- Blink counts non-ASCII letters as part of the word.
            helpers.expect_equal(complete('x = naï', 5, { 've' }), { 'naïve' })
        end,
    },
}
