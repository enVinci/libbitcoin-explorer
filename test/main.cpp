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
#define BOOST_TEST_MODULE libbitcoin_explorer_test
#include <boost/test/unit_test.hpp>

// The online tests (test/commands, suite 'network') require reachable
// libbitcoin community servers, so the suite is disabled unless selected
// explicitly with --run_test=network. Decorate it here only, as a test unit
// can be disabled once (the suite is reopened in each test file).
BOOST_AUTO_TEST_SUITE(network, *boost::unit_test::disabled())
BOOST_AUTO_TEST_SUITE_END()
