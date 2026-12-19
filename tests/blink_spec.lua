local helpers = require 'tests.helpers'

return {
    {
        name = 'Blink requests fresh Minuet suggestions when the user types more characters',
        run = function()
            helpers.setup_root_config {
                provider = 'test',
                provider_options = { test = { name = 'test' } },
                throttle = 0,
                debounce = 0,
            }
            package.loaded['minuet.backends.test'] = {
                complete = function(_, callback)
                    callback { 'erse_word()' }
                end,
            }

            local source = require('minuet.blink').new()
            local response
            source:get_completions({ line = 'rev', cursor = { 1, 3 }, trigger = { kind = 'keyword' } }, function(result)
                response = result
            end)

            helpers.expect_equal(response.items[1].insertText, 'reverse_word()')
            helpers.expect_equal(response.is_incomplete_forward, true)
            helpers.expect_equal(response.is_incomplete_backward, false)
        end,
    },
    {
        name = 'Blink preserves the typed keyword before punctuation and whitespace',
        run = function()
            helpers.setup_root_config {
                provider = 'test',
                provider_options = { test = { name = 'test' } },
                throttle = 0,
                debounce = 0,
                add_single_line_entry = false,
            }
            package.loaded['minuet.backends.test'] = {
                complete = function(_, callback)
                    callback { '(value)', '[i]', '.name', ' or fallback', 'print_text' }
                end,
            }

            local ctx = {
                line = 'obj.print',
                cursor = { 1, 9 },
                bounds = { start_col = 5 },
                trigger = { kind = 'keyword' },
            }
            local response
            require('minuet.blink').new():get_completions(ctx, function(result)
                response = result
            end)
            helpers.expect_equal(response.items[1].insertText, 'print(value)')
            helpers.expect_equal(response.items[2].insertText, 'print[i]')
            helpers.expect_equal(response.items[3].insertText, 'print.name')
            helpers.expect_equal(response.items[4].insertText, 'print or fallback')
            helpers.expect_equal(response.items[5].insertText, 'print_text')
        end,
    },
}
