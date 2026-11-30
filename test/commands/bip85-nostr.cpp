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
#include "command.hpp"

BX_USING_NAMESPACES()

BOOST_AUTO_TEST_SUITE(offline)
BOOST_AUTO_TEST_SUITE(bip85_nostr__invoke)

// BIP85 test vectors.
#define BIP85_ROOT "xprv9s21ZrQH143K2LBWUUQRFXhucrQqBpKdRRxNVq2zBqsx8HVqFk2uYo8kmbaLLHRdqtQpUm98uKfu3vca1LqdGhUtyoFnCNkfmXRyPXLjbKb"

BOOST_AUTO_TEST_CASE(bip85_nostr__invoke__1_1__okay_output)
{
    BX_DECLARE_COMMAND(bip85_nostr);
    command.set_identity_option(1);
    command.set_index_option(1);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("nsec1lahtplxlrmu852sxkrtcsn2ftdyx6ra2yy8flq8j8ltyn4hpznfq23uvqz\n");
}

BOOST_AUTO_TEST_CASE(bip85_nostr__invoke__1_2__okay_output)
{
    BX_DECLARE_COMMAND(bip85_nostr);
    command.set_identity_option(1);
    command.set_index_option(2);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("nsec1j9mzs6yk2g5g76vrezspmdgk6p5h65vcmnuaayqst9l4uv30hfhqje0jyh\n");
}

BOOST_AUTO_TEST_CASE(bip85_nostr__invoke__2_1__okay_output)
{
    BX_DECLARE_COMMAND(bip85_nostr);
    command.set_identity_option(2);
    command.set_index_option(1);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("nsec1lgh8ss53k87ng7arvfr89ccfpjevac6ts4n3sqekuw4zjrgzw9dsq3uelh\n");
}

BOOST_AUTO_TEST_CASE(bip85_nostr__invoke__0_identity__invalid_identity)
{
    BX_DECLARE_COMMAND(bip85_nostr);
    command.set_identity_option(0);
    command.set_index_option(1);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_NOSTR_INVALID_IDENTITY "\n");
}

BOOST_AUTO_TEST_CASE(bip85_nostr__invoke__0_index__invalid_index)
{
    BX_DECLARE_COMMAND(bip85_nostr);
    command.set_identity_option(1);
    command.set_index_option(0);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_NOSTR_INVALID_INDEX "\n");
}

BOOST_AUTO_TEST_SUITE_END()
BOOST_AUTO_TEST_SUITE_END()
