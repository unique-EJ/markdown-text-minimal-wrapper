#!/bin/env bash
# 
# generate.sh
# ====================
# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.
# 
# This Source Code Form is "Incompatible With Secondary Licenses", as
# defined by the Mozilla Public License, v. 2.0.
# (this MPL-2.0 licensed script in the Source Code Form can NOT be
# distributed under the terms of licenses of a Larger Work)
# ====================
# From E. D. Jones.

if test \! \( "$(var=$(builtin type npm); var=${var/\/npm/\\a}; printf '%b' "$var" | tr -C -d "\\a " | tr -s "\\a ")" == $' \a' \); then
    printf '%s' "\
You should install Node.js® if you want to use this.
Check https://nodejs.org/en/download to know how to do that.
";
    return 1; exit 1;
fi
if test \! -d "markdeep-rasterizer-node-js" || test \! -r "markdeep-rasterizer-node-js/package.json"; then
    printf '%s' "\
You should have initialised and updated this submodule library with a recurse,
if you want to use this. Check the README to know how to do that.
";
    return 1; exit 1;
fi

if ! { npm ls ./markdeep-rasterizer-node-js; }; then
    # Add package markdeep-rasterizer to the local installation.
    npm install ./markdeep-rasterizer-node-js --install-links;
    # npm install puppeteer cheerio;
fi
npm cache verify;

declare -a files;
for file in "$@"; do
    if test \! -r "${file}"; then
        continue;
    fi
    if (( "$( expr match $( basename ${file} ) '.\+\.md$' )" != 0 )); then
        # Open the file to read on file descriptor 6.
        exec 6<${file};
        filename_escaped="$( basename ${file} )";
        filename_escaped="${file//\</\&lt\;}";
        filename_escaped="${filename_escaped//\>/\&gt\;}";
        filename_escaped="${filename_escaped//\&/\&amp\;}";
        filename_escaped="${filename_escaped//\"/\&apos\;}";
        printf '%s%s' "\
<!DOCTYPE html>
                    <meta charset=\"utf-8\" emacsmode=\"-*- markdown -*\">
                    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\"/>
                    <!-- This Markdeep Markdown text document's title. -->
                            **Untitled document, file \"${filename_escaped}\"**

$( cat <& 6; )




<!-- Markdeep: --><style class=\"fallback\">body{visibility:hidden;white-space:pre;font-family:monospace}</style>" "\
<script src=\"markdeep.min.js\" charset=\"utf-8\"></script><script>window.alreadyProcessedMarkdeep||(document.body.style.visibility=\"visible\")</script>
\
" >| ${file};
        exec 6<&-;
        mv -T -n -v "${file}" "${file}.html";
        files["${#files[*]}"]="${file}.html";
    else
        files["${#files[*]}"]="${file}";
    fi;
done

npm exec -- markdeep-rasterizer "${files[@]}" "$( dirname $0 || echo -n '.' )/output";