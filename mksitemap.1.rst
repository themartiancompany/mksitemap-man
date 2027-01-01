..
   SPDX-License-Identifier: AGPL-3.0-or-later

   -------------------------------------------------------
   Copyright © 2024, 2025, 2026, 2027
               Pellegrino Prevete

   All rights reserved
   -------------------------------------------------------

   This program is free software: you can redistribute it
   and/or modify it under the terms of the
   GNU Affero General Public License as published by
   the Free Software Foundation, either version 3 of the
   License, or (at your option) any later version.

   This program is distributed in the hope that it will
   be useful, but WITHOUT ANY WARRANTY; without even the
   implied warranty of MERCHANTABILITY or FITNESS FOR A
   PARTICULAR PURPOSE.
   See the GNU Affero General Public License
   for more details.

   You should have received a copy of the
   GNU Affero General Public License
   along with this program.
   If not, see <https://www.gnu.org/licenses/>.

.. role:: man(strong)
.. role:: command(strong)
.. role:: subcommand(strong)

:lang: en

============
mksitemap
============

---------------------
Creates sitemaps
---------------------
:Version: mksitemap |version|
:Manual section: 1

Synopsis
========

:command:`mksitemap` *[options]* *input-directory* ( *output-file* )

Description
===========

Creates a sitemap which maps HTML files in a directory tree
with a website.

Arguments
===========

* *input-directory*

  Input directory tree.
 

* *output-file*

  Output sitemap file.
  Default: 'sitemap.xml'.


Options
=========

-d target-domain, --domain target

  Target internet domain.


-p, --parent

  Creates parent directory if it doesn't
  exist.


-h, --help

  Displays help message.


-c, --color

  Enable color output.


-v, --verbose

  Enable verbose output


Bugs
====

https://github.com/themartiancompany/mksitemap/-/issues


Copyright
=========

Copyright Pellegrino Prevete. AGPL-3.0.


See also
========

:man:`alsangue`

  Builds static websites.

.. include:: variables.rst
