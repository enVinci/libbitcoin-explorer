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
#include <bitcoin/explorer/commands/bip85-nostr.hpp>

#include <iostream>
#include <string>
#include <bitcoin/system.hpp>
#include <bitcoin/explorer/define.hpp>

namespace libbitcoin {
namespace explorer {
namespace commands {
using namespace bc::wallet;

console_result bip85_nostr::invoke(std::ostream& output, std::ostream& error)
{
    // Bound parameters.
    const auto identity = get_identity_option();
    const auto index = get_index_option();
    const auto& private_key = get_hd_private_key_argument();

    if (identity < bip85_minimum_nostr_index ||
        identity >= hd_first_hardened_key)
    {
        error << BX_BIP85_NOSTR_INVALID_IDENTITY << std::endl;
        return console_result::failure;
    }

    if (index < bip85_minimum_nostr_index || index >= hd_first_hardened_key)
    {
        error << BX_BIP85_NOSTR_INVALID_INDEX << std::endl;
        return console_result::failure;
    }

    std::string nsec;
    if (!bc::wallet::bip85_nostr(nsec, private_key, identity, index))
    {
        error << BX_BIP85_NOSTR_INVALID_KEY << std::endl;
        return console_result::failure;
    }

    output << nsec << std::endl;
    return console_result::okay;
}

} //namespace commands
} //namespace explorer
} //namespace libbitcoin
