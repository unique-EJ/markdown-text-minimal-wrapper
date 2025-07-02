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

if test \! \( "$( var=$(builtin type npm); var=${var/\/npm/\\a}; printf '%b' "$var" | tr -C -d "\\a " | tr -s "\\a " )" == $' \a' \); then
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

if ! { npm ls markdeep-rasterizer; }; then
    # Add package markdeep-rasterizer to the local installation.
    # "--yes" skips user prompts.
    npm install ./markdeep-rasterizer-node-js --yes --no-save --install-links;
    # npm install puppeteer cheerio;
fi
npm cache verify --yes;

output_directory="$( dirname $0 || echo -n '.' )/output";

declare -a files;
declare -i i=1;
while (( i < ( $# + 1 ) )); do
    file="${!i}";
    let i+=1;
    if test \! -r "${file}"; then
        continue;
    fi
    base_filename="$( basename \"${file}\" )";
    if (( "$( expr match ${base_filename} '.\+\.md$' )" != 0 )); then
        # Open the file to read on file descriptor 6.
        exec 6<${file};
        filename_escaped="${base_filename//\</\&lt\;}";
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
" >| "${output_directory}/.wrapped/${base_filename}.html";
        exec 6<&-;
        printf '%s\n' "Converted '${base_filename}' to Markdeep-wrapped Markdown in HTML";
        files["${#files[*]}"]="${output_directory}/.wrapped/${base_filename}.html";
    elif (( "$( expr match ${base_filename} '.\+\.md\.html$' )" != 0 )); then
        cp --link -v -t "${output_directory}/.wrapped/" "${file}" || \
            cp -v -t "${output_directory}/.wrapped/" "${file}";
        files["${#files[*]}"]="${output_directory}/.wrapped/${base_filename}";
    fi
done

npm exec -- markdeep-rasterizer "${files[@]}" "${output_directory}";
