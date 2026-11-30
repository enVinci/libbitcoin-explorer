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
#include <bitcoin/explorer/commands/bip85-hex.hpp>

#include <iostream>
#include <bitcoin/system.hpp>
#include <bitcoin/explorer/define.hpp>

namespace libbitcoin {
namespace explorer {
namespace commands {
using namespace bc::wallet;

console_result bip85_hex::invoke(std::ostream& output, std::ostream& error)
{
    // Bound parameters.
    const auto bytes = get_bytes_option();
    const auto index = get_index_option();
    const auto& private_key = get_hd_private_key_argument();

    if (bytes < bip85_minimum_hex_size || bytes > bip85_maximum_hex_size)
    {
        error << BX_BIP85_HEX_INVALID_BYTES << std::endl;
        return console_result::failure;
    }

    if (index >= hd_first_hardened_key)
    {
        error << BX_BIP85_HEX_INVALID_INDEX << std::endl;
        return console_result::failure;
    }

    data_chunk entropy;
    if (!bc::wallet::bip85_hex(entropy, private_key, bytes, index))
    {
        error << BX_BIP85_HEX_INVALID_KEY << std::endl;
        return console_result::failure;
    }

    output << encode_base16(entropy) << std::endl;
    return console_result::okay;
}

} //namespace commands
} //namespace explorer
} //namespace libbitcoin
