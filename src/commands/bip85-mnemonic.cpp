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
#include <bitcoin/explorer/commands/bip85-mnemonic.hpp>

#include <iostream>
#include <bitcoin/system.hpp>
#include <bitcoin/explorer/define.hpp>

namespace libbitcoin {
namespace explorer {
namespace commands {
using namespace bc::wallet;

console_result bip85_mnemonic::invoke(std::ostream& output,
    std::ostream& error)
{
    // Bound parameters.
    const dictionary& language = get_language_option();
    const auto words = get_words_option();
    const auto index = get_index_option();
    const auto& private_key = get_hd_private_key_argument();

    if (words < bip85_minimum_words || words > bip85_maximum_words ||
        (words % mnemonic_word_multiple) != 0u)
    {
        error << BX_BIP85_MNEMONIC_INVALID_WORDS << std::endl;
        return console_result::failure;
    }

    if (index >= hd_first_hardened_key)
    {
        error << BX_BIP85_MNEMONIC_INVALID_INDEX << std::endl;
        return console_result::failure;
    }

    // Language parser defaults to 'en'.
    word_list mnemonic;
    if (!bc::wallet::bip85_mnemonic(mnemonic, private_key, language, words,
        index))
    {
        error << BX_BIP85_MNEMONIC_INVALID_KEY << std::endl;
        return console_result::failure;
    }

    output << join(mnemonic) << std::endl;
    return console_result::okay;
}

} //namespace commands
} //namespace explorer
} //namespace libbitcoin
