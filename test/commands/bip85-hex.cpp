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
BOOST_AUTO_TEST_SUITE(bip85_hex__invoke)

// BIP85 test vectors.
#define BIP85_ROOT "xprv9s21ZrQH143K2LBWUUQRFXhucrQqBpKdRRxNVq2zBqsx8HVqFk2uYo8kmbaLLHRdqtQpUm98uKfu3vca1LqdGhUtyoFnCNkfmXRyPXLjbKb"

BOOST_AUTO_TEST_CASE(bip85_hex__invoke__64_bytes__okay_output)
{
    BX_DECLARE_COMMAND(bip85_hex);
    command.set_bytes_option(64);
    command.set_index_option(0);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("492db4698cf3b73a5a24998aa3e9d7fa96275d85724a91e71aa2d645442f878555d078fd1f1f67e368976f04137b1f7a0d19232136ca50c44614af72b5582a5c\n");
}

BOOST_AUTO_TEST_CASE(bip85_hex__invoke__16_bytes__okay_output)
{
    BX_DECLARE_COMMAND(bip85_hex);
    command.set_bytes_option(16);
    command.set_index_option(0);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("3c678a761e24067fecc41c328a3d253d\n");
}

BOOST_AUTO_TEST_CASE(bip85_hex__invoke__32_bytes_index_5__okay_output)
{
    BX_DECLARE_COMMAND(bip85_hex);
    command.set_bytes_option(32);
    command.set_index_option(5);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("da6ab84ed0c8ad8dbbd8d5cdf14d5dbc84b4a94ceefcc5799f6548c81edf382e\n");
}

BOOST_AUTO_TEST_CASE(bip85_hex__invoke__15_bytes__invalid_bytes)
{
    BX_DECLARE_COMMAND(bip85_hex);
    command.set_bytes_option(15);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_HEX_INVALID_BYTES "\n");
}

BOOST_AUTO_TEST_CASE(bip85_hex__invoke__65_bytes__invalid_bytes)
{
    BX_DECLARE_COMMAND(bip85_hex);
    command.set_bytes_option(65);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_HEX_INVALID_BYTES "\n");
}

BOOST_AUTO_TEST_CASE(bip85_hex__invoke__hardened_index__invalid_index)
{
    BX_DECLARE_COMMAND(bip85_hex);
    command.set_bytes_option(64);
    command.set_index_option(2147483648u);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_HEX_INVALID_INDEX "\n");
}

BOOST_AUTO_TEST_CASE(bip85_hex__invoke__public_key__invalid_key)
{
    BX_DECLARE_COMMAND(bip85_hex);
    command.set_bytes_option(64);
    command.set_index_option(0);
    command.set_hd_private_key_argument({ "xpub661MyMwAqRbcEpFyaVwRcfeeAtFKbH3UnesyJDSbkBQw15pyoHMA6bTEcsSY1NQ8Yxfme29GEXRdj9fWwnPrAG7wX9VbT3GUh9d4GMhawAT" });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_HEX_INVALID_KEY "\n");
}

BOOST_AUTO_TEST_SUITE_END()
BOOST_AUTO_TEST_SUITE_END()
