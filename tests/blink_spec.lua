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
}
