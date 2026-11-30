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
#include <bitcoin/explorer/commands/bip85-wif.hpp>

#include <iostream>
#include <bitcoin/system.hpp>
#include <bitcoin/explorer/define.hpp>

namespace libbitcoin {
namespace explorer {
namespace commands {
using namespace bc::wallet;

console_result bip85_wif::invoke(std::ostream& output, std::ostream& error)
{
    // Bound parameters.
    const auto index = get_index_option();
    const auto& wif_version = get_version_option();
    const auto& private_key = get_hd_private_key_argument();

    if (index >= hd_first_hardened_key)
    {
        error << BX_BIP85_WIF_INVALID_INDEX << std::endl;
        return console_result::failure;
    }

    ec_secret secret;
    if (!bip85_hd_seed(secret, private_key, index))
    {
        error << BX_BIP85_WIF_INVALID_KEY << std::endl;
        return console_result::failure;
    }

    // Payment address version is unused in this scenario.
    const uint8_t payment_version = 0;

    // ec_private requires a composite version.
    const auto version = ec_private::to_version(payment_version, wif_version);

    // BIP85 specifies the compressed public key format.
    output << ec_private(secret, version, true) << std::endl;
    return console_result::okay;
}

} //namespace commands
} //namespace explorer
} //namespace libbitcoin
