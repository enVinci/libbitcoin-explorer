/**
 * Copyright (c) 2011-2023 libbitcoin developers (see AUTHORS)
 *
 * This file is part of libbitcoin.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Affero General Public License for more details.
 *
 * You should have received a copy of the GNU Affero General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */
#include <bitcoin/explorer/commands/bip85-dice.hpp>

#include <iostream>
#include <cstdint>
#include <vector>
#include <bitcoin/system.hpp>
#include <bitcoin/explorer/define.hpp>

namespace libbitcoin {
namespace explorer {
namespace commands {
using namespace bc::wallet;

console_result bip85_dice::invoke(std::ostream& output, std::ostream& error)
{
    // Bound parameters.
    const auto sides = get_sides_option();
    const auto rolls = get_rolls_option();
    const auto index = get_index_option();
    const auto& private_key = get_hd_private_key_argument();

    if (sides < bip85_minimum_dice_sides || sides >= hd_first_hardened_key)
    {
        error << BX_BIP85_DICE_INVALID_SIDES << std::endl;
        return console_result::failure;
    }

    if (rolls < bip85_minimum_dice_rolls || rolls >= hd_first_hardened_key)
    {
        error << BX_BIP85_DICE_INVALID_ROLLS << std::endl;
        return console_result::failure;
    }

    if (index >= hd_first_hardened_key)
    {
        error << BX_BIP85_DICE_INVALID_INDEX << std::endl;
        return console_result::failure;
    }

    std::vector<uint32_t> values;
    if (!bc::wallet::bip85_dice(values, private_key, sides, rolls, index))
    {
        error << BX_BIP85_DICE_INVALID_KEY << std::endl;
        return console_result::failure;
    }

    auto separator = "";
    for (const auto value: values)
    {
        output << separator << value;
        separator = ",";
    }

    output << std::endl;
    return console_result::okay;
}

} //namespace commands
} //namespace explorer
} //namespace libbitcoin
