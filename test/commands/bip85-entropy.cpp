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
BOOST_AUTO_TEST_SUITE(bip85_entropy__invoke)

// BIP85 test vectors.
#define BIP85_ROOT "xprv9s21ZrQH143K2LBWUUQRFXhucrQqBpKdRRxNVq2zBqsx8HVqFk2uYo8kmbaLLHRdqtQpUm98uKfu3vca1LqdGhUtyoFnCNkfmXRyPXLjbKb"

BOOST_AUTO_TEST_CASE(bip85_entropy__invoke__test_case_1__okay_output)
{
    BX_DECLARE_COMMAND(bip85_entropy);
    command.set_path_argument("0'/0'");
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("efecfbccffea313214232d29e71563d941229afb4338c21f9517c41aaa0d16f00b83d2a09ef747e7a64e8e2bd5a14869e693da66ce94ac2da570ab7ee48618f7\n");
}

BOOST_AUTO_TEST_CASE(bip85_entropy__invoke__test_case_2_full_path__okay_output)
{
    BX_DECLARE_COMMAND(bip85_entropy);
    command.set_path_argument("m/83696968'/0'/1'");
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("70c6e3e8ebee8dc4c0dbba66076819bb8c09672527c4277ca8729532ad711872218f826919f6b67218adde99018a6df9095ab2b58d803b5b93ec9802085a690e\n");
}

BOOST_AUTO_TEST_CASE(bip85_entropy__invoke__h_markers__okay_output)
{
    BX_DECLARE_COMMAND(bip85_entropy);
    command.set_path_argument("m/83696968h/0H/1h");
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("70c6e3e8ebee8dc4c0dbba66076819bb8c09672527c4277ca8729532ad711872218f826919f6b67218adde99018a6df9095ab2b58d803b5b93ec9802085a690e\n");
}

BOOST_AUTO_TEST_CASE(bip85_entropy__invoke__dice_path__okay_output)
{
    BX_DECLARE_COMMAND(bip85_entropy);
    command.set_path_argument("89101'/6'/10'/0'");
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("5e41f8f5d5d9ac09a20b8a5797a3172b28c806aead00d27e36609e2dd116a59176a738804236586f668da8a51b90c708a4226d7f92259c69f64c51124b6f6cd2\n");
}

BOOST_AUTO_TEST_CASE(bip85_entropy__invoke__unhardened__invalid_path)
{
    BX_DECLARE_COMMAND(bip85_entropy);
    command.set_path_argument("0'/0");
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_ENTROPY_INVALID_PATH "\n");
}

BOOST_AUTO_TEST_CASE(bip85_entropy__invoke__element_overflow__invalid_path)
{
    BX_DECLARE_COMMAND(bip85_entropy);
    command.set_path_argument("0'/2147483648'");
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_ENTROPY_INVALID_PATH "\n");
}

BOOST_AUTO_TEST_CASE(bip85_entropy__invoke__wrong_purpose__invalid_path)
{
    BX_DECLARE_COMMAND(bip85_entropy);
    command.set_path_argument("m/44'/0'/0'");
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_ENTROPY_INVALID_PATH "\n");
}

BOOST_AUTO_TEST_CASE(bip85_entropy__invoke__purpose_only__invalid_path)
{
    BX_DECLARE_COMMAND(bip85_entropy);
    command.set_path_argument("m/83696968'");
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_ENTROPY_INVALID_PATH "\n");
}

BOOST_AUTO_TEST_CASE(bip85_entropy__invoke__empty__invalid_path)
{
    BX_DECLARE_COMMAND(bip85_entropy);
    command.set_path_argument("");
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_ENTROPY_INVALID_PATH "\n");
}

BOOST_AUTO_TEST_CASE(bip85_entropy__invoke__trailing_separator__invalid_path)
{
    BX_DECLARE_COMMAND(bip85_entropy);
    command.set_path_argument("0'/0'/");
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_ENTROPY_INVALID_PATH "\n");
}

BOOST_AUTO_TEST_SUITE_END()
BOOST_AUTO_TEST_SUITE_END()
