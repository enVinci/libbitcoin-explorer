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
#include <bitcoin/explorer/commands/bip85-entropy.hpp>

#include <cstdint>
#include <iostream>
#include <string>
#include <utility>
#include <vector>
#include <bitcoin/system.hpp>
#include <bitcoin/explorer/define.hpp>

namespace libbitcoin {
namespace explorer {
namespace commands {
using namespace bc::wallet;

static bool parse_element(uint32_t& out, const std::string& token)
{
    // Every BIP85 path element is hardened, which must be explicit.
    if (token.size() < 2)
        return false;

    const auto marker = token.back();
    if (marker != '\'' && marker != 'h' && marker != 'H')
        return false;

    // Ten digits is sufficient to exceed the maximum element.
    static constexpr size_t maximum_digits = 10;
    const auto digits = token.size() - 1u;
    if (digits > maximum_digits)
        return false;

    uint64_t value = 0;
    for (size_t position = 0; position < digits; ++position)
    {
        const auto character = token[position];
        if (character < '0' || character > '9')
            return false;

        value = value * 10u + static_cast<uint64_t>(character - '0');
    }

    if (value >= hd_first_hardened_key)
        return false;

    out = static_cast<uint32_t>(value);
    return true;
}

// Parse "0'/0'" or "m/83696968'/0'/0'" into the elements following purpose.
static bool parse_path(bip85_path& out, const std::string& text)
{
    std::vector<std::string> tokens;
    size_t start = 0;
    while (true)
    {
        const auto end = text.find('/', start);
        tokens.push_back(text.substr(start, end - start));
        if (end == std::string::npos)
            break;

        start = end + 1u;
    }

    size_t first = 0;
    if (tokens.front() == "m" || tokens.front() == "M")
    {
        uint32_t purpose;
        if (tokens.size() < 2u || !parse_element(purpose, tokens[1]) ||
            purpose != bip85_purpose)
            return false;

        first = 2;
    }

    if (first >= tokens.size())
        return false;

    bip85_path path;
    for (auto token = tokens.begin() + first; token != tokens.end(); ++token)
    {
        uint32_t element;
        if (!parse_element(element, *token))
            return false;

        path.push_back(element);
    }

    out = std::move(path);
    return true;
}

console_result bip85_entropy::invoke(std::ostream& output,
    std::ostream& error)
{
    // Bound parameters.
    const auto& text = get_path_argument();
    const auto& private_key = get_hd_private_key_argument();

    bip85_path path;
    if (!parse_path(path, text))
    {
        error << BX_BIP85_ENTROPY_INVALID_PATH << std::endl;
        return console_result::failure;
    }

    long_hash entropy;
    if (!bc::wallet::bip85_entropy(entropy, private_key, path))
    {
        error << BX_BIP85_ENTROPY_INVALID_KEY << std::endl;
        return console_result::failure;
    }

    output << encode_base16(entropy) << std::endl;
    return console_result::okay;
}

} //namespace commands
} //namespace explorer
} //namespace libbitcoin
