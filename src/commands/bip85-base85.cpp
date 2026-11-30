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
#include <bitcoin/explorer/commands/bip85-base85.hpp>

#include <iostream>
#include <string>
#include <bitcoin/system.hpp>
#include <bitcoin/explorer/define.hpp>

namespace libbitcoin {
namespace explorer {
namespace commands {
using namespace bc::wallet;

console_result bip85_base85::invoke(std::ostream& output,
    std::ostream& error)
{
    // Bound parameters.
    const auto length = get_length_option();
    const auto index = get_index_option();
    const auto& private_key = get_hd_private_key_argument();

    if (length < bip85_minimum_base85_length ||
        length > bip85_maximum_base85_length)
    {
        error << BX_BIP85_BASE85_INVALID_LENGTH << std::endl;
        return console_result::failure;
    }

    if (index >= hd_first_hardened_key)
    {
        error << BX_BIP85_BASE85_INVALID_INDEX << std::endl;
        return console_result::failure;
    }

    std::string password;
    if (!bc::wallet::bip85_base85(password, private_key, length, index))
    {
        error << BX_BIP85_BASE85_INVALID_KEY << std::endl;
        return console_result::failure;
    }

    output << password << std::endl;
    return console_result::okay;
}

} //namespace commands
} //namespace explorer
} //namespace libbitcoin
