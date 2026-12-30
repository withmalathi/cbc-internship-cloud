# Day 1 – Linux and the Shell: Detailed Learning Notes

## 1. What I worked on

I created a Bash script named `inventory.sh` to analyse access logs and server inventory data using Linux shell commands.

I used Google Colab to practise Linux commands, inspect input files, process data, and execute the Bash script.

The assignment helped me understand how individual Linux commands can be connected using pipes to perform practical tasks.

## 2. Understanding Google Colab commands

In Google Colab, a normal code cell runs Python by default. To execute a shell command, I need to put `!` before the command.

Examples:

``` bash
!pwd
!ls
!cat data/servers.csv
```

Important differences:

| Command | Purpose | Needs `!`? |
| --- | --- | --- |
| `!pwd` | Runs a shell command | Yes |
| `%cd folder` | Changes the working directory | No |
| `%%writefile file` | Writes the cell contents into a file | No |

If I enter a Linux command such as `tail` directly into an ordinary Python cell without `!`, Colab may show a `SyntaxError`. This happens because Python tries to interpret the shell command as Python code.

## 3. Opening the GitHub repository

I checked whether the repository folder existed and cloned it if required.

``` bash
!test -d /content/cbc-internship-cloud || git clone -q https://github.com/withmalathi/cbc-internship-cloud.git /content/cbc-internship-cloud
```

What each part means:

- `test -d`: Checks whether a directory exists.
- `/content/cbc-internship-cloud`: The repository folder path.
- `||`: Runs the next command if the previous command fails.
- `git clone`: Downloads a Git repository.
- `-q`: Quiet mode, which reduces command output.

I moved into the repository:

``` python
%cd /content/cbc-internship-cloud
```

`%cd` is an IPython magic command used to change the working directory in Colab.

I updated the local repository:

``` bash
!git pull -q
```

I created the Day 1 folder:

``` bash
!mkdir -p day-01
```

- `mkdir`: Creates a directory.
- `-p`: Creates parent directories if necessary and avoids an error if the directory already exists.

## 4. Exploring files and folders

Commands practised:

``` bash
!pwd
!ls
!ls data
!ls -la day-01
```

What I learned:

- `pwd`: Prints the current working directory.
- `ls`: Lists files and directories.
- `ls data`: Lists the contents of the `data` folder.
- `ls -la`: Displays detailed file information, including hidden files.

I inspected the input files:

``` bash
!head -5 data/access.log
!head -5 data/servers.csv
```

`head -5` displays the first five lines of a file. It helped me understand the structure of the input data before processing it.

The CSV header contained these columns:

1. `name`
2. `env`
3. `cpu_pct`
4. `mem_pct`
5. `disk_pct`
6. `uptime_days`

## 5. Counting access log lines

Command:

``` bash
!wc -l < data/access.log
```

Explanation:

- `wc`: Counts lines, words, or characters.
- `-l`: Counts lines.
- `<`: Redirects the contents of the file as input to the command.

Output:

``` text
500
```

There were 500 lines in the access log.

## 6. Counting HTTP 5xx errors

Command:

``` bash
!grep -cE 'HTTP/[0-9.]+" 5[0-9][0-9] ' data/access.log
```

Explanation:

- `grep`: Searches for matching text.
- `-c`: Counts matching lines.
- `-E`: Enables extended regular expressions.
- `HTTP/[0-9.]+`: Matches the HTTP version.
- `5[0-9][0-9]`: Matches a three-digit status code beginning with 5.

Output:

``` text
29
```

There were 29 matching server-side error responses.

I also practised inspecting matching lines:

``` bash
!grep -nE ' 5[0-9][0-9] ' data/access.log | head -5
!grep -nE ' 5[0-9][0-9] ' data/access.log
```

Additional learning:

- `-n` displays line numbers.
- `head -5` displays the first five matching lines.
- A broad search can match other three-digit numbers in a log line. The corrected pattern checks for the HTTP version followed by the status code in the expected position.

## 7. Finding the top three visitor IP addresses

The first field in the access log contains the visitor IP address.

I practised the command one stage at a time.

**Step 1 – Extract the first field**

``` bash
!cut -d' ' -f1 data/access.log
```

- `cut`: Extracts selected fields.
- `-d' '`: Uses a space as the delimiter.
- `-f1`: Selects the first field.

**Step 2 – Sort the IP addresses**

``` bash
!cut -d' ' -f1 data/access.log | sort
```

`sort` arranges the extracted IP addresses alphabetically. This brings identical addresses together.

**Step 3 – Count repeated IP addresses**

``` bash
!cut -d' ' -f1 data/access.log | sort | uniq -c
```

- `uniq`: Removes or identifies consecutive duplicate lines.
- `-c`: Displays the count of each repeated line.

Important: `uniq -c` counts consecutive duplicates. That is why I used `sort` before `uniq`.

**Step 4 – Sort by count**

``` bash
!cut -d' ' -f1 data/access.log | sort | uniq -c | sort -rn
```

- `-r`: Reverse order.
- `-n`: Numeric sorting.

**Step 5 – Display the top three**

``` bash
!cut -d' ' -f1 data/access.log | sort | uniq -c | sort -rn | head -3
```

Output:

``` text
     99 192.0.2.10
     97 198.51.100.23
     90 10.0.0.9
```

The three IP addresses with the highest request counts were identified.

## 8. Counting servers

Command:

``` bash
!tail -n +2 data/servers.csv | wc -l
```

Explanation:

- `tail`: Displays lines from a file.
- `-n +2`: Starts from the second line.
- The first line is skipped because it contains the CSV header.
- `wc -l`: Counts the remaining lines.

Output:

``` text
12
```

There were 12 server records.

## 9. Counting production servers

Command:

``` bash
!grep -c ',prod,' data/servers.csv
```

Explanation:

- `grep`: Searches for matching text.
- `-c`: Counts matching lines.
- `,prod,`: Matches the production environment field.

Output:

``` text
6
```

There were 6 production servers.

## 10. Finding the server with the fullest disk

The disk usage percentage is in column 5 (`disk_pct`).

My first attempt was:

``` bash
!tail -n +2 data/servers.csv | sort -t, -k5 -rn
```

I learned that the sort key could extend beyond the intended column.

I corrected the command:

``` bash
!tail -n +2 data/servers.csv | sort -t, -k5,5nr
```

Explanation:

- `-t,`: Uses a comma as the field delimiter.
- `-k5,5`: Sorts using only column 5.
- `n`: Sorts numerically.
- `r`: Sorts in reverse order, highest first.

To display only the server name and disk usage:

``` bash
!tail -n +2 data/servers.csv | sort -t, -k5,5nr | head -1 | cut -d, -f1,5
```

- `head -1`: Selects the first row.
- `cut -d, -f1,5`: Displays columns 1 and 5.

Output:

``` text
web-11,91
```

The server with the fullest disk was `web-11`, with 91% disk usage.

## 11. Finding the server with the highest CPU usage

CPU usage is in column 3 (`cpu_pct`).

Command:

``` bash
!tail -n +2 data/servers.csv | sort -t, -k3,3nr | head -1 | cut -d, -f1,3
```

Explanation:

- `-t,`: Uses comma as the delimiter.
- `-k3,3`: Selects only column 3.
- `n`: Sorts numerically.
- `r`: Sorts in descending order.
- `head -1`: Selects the first row.
- `cut -d, -f1,3`: Displays the server name and CPU percentage.

Output:

``` text
web-03,91
```

The server with the highest CPU usage was `web-03`, with 91% CPU usage.

I also identified that memory usage is in column 4. The corresponding numeric descending sort key would be `-k4,4nr`.

## 12. Understanding pipes

The pipe symbol is:

``` text
|
```

A pipe sends the output of one command to another command.

For example:

``` bash
!cut -d' ' -f1 data/access.log | sort | uniq -c | sort -rn | head -3
```

This connects five operations:

1. Extract IP addresses.
2. Sort the addresses.
3. Count repeated addresses.
4. Sort the counts from highest to lowest.
5. Display the top three.

This helped me understand how small Linux commands can work together to solve a larger task.

## 13. Creating the Bash script

I created the script using the Colab cell magic:

``` python
%%writefile day-01/inventory.sh
```

I pasted the complete Bash script below that line.

Important:

- `%%writefile` writes the entire cell into the specified file.
- It creates the file if it does not exist.
- If the file already exists, it overwrites its contents.
- It does not need `!`.

The script begins with:

``` bash
#!/usr/bin/env bash
```

This identifies Bash as the script interpreter.

It also contains:

``` bash
set -euo pipefail
```

Meaning:

- `-e`: Exit when a command fails.
- `-u`: Treat the use of an unset variable as an error.
- `-o pipefail`: Make a pipeline report a failure if a command within it fails.

I used `echo` to print headings and descriptions in the output.

I checked the script contents:

``` bash
!cat day-01/inventory.sh
```

I executed the script:

``` bash
!bash day-01/inventory.sh
```

The script successfully displayed the access log analysis and server inventory results.

## 14. Final script output

``` text
Total lines in access.log:
500 lines

Failed requests (5xx):
29 requests

Top 3 visitor IP addresses:
     99 192.0.2.10
     97 198.51.100.23
     90 10.0.0.9

Total servers:
12 servers

Production servers:
6 servers

Server with the fullest disk:
web-11,91

Server with the highest CPU usage:
web-03,91
```

These are the results from the input data used in this run.

## 15. Commands practised

| Command | Purpose |
| --- | --- |
| `pwd` | Show current directory |
| `ls` | List files and folders |
| `mkdir` | Create directories |
| `head` | Display the first lines |
| `tail` | Display lines from the end or a selected position |
| `wc` | Count lines, words, or characters |
| `grep` | Search for matching text |
| `cut` | Extract fields |
| `sort` | Sort data |
| `uniq` | Identify repeated consecutive lines |
| `cat` | Display file contents |
| `echo` | Print text |
| `git clone` | Clone a repository |
| `git pull` | Update a local repository |
| `bash` | Execute a Bash script |

Other concepts practised:

- Pipes (`|`)
- Input redirection (`<`)
- Conditional execution (`||`)
- Numeric sorting
- CSV field selection
- Bash scripting
- Google Colab shell commands

## 16. Day 1 project files

Expected folder structure:

``` text
cbc-internship-cloud/
├── data/
│   ├── access.log
│   └── servers.csv
├── day-01/
│   ├── inventory.sh
│   ├── README.md
│   └── output_day1.png
└── notes/
    └── notes.md
```

## 17. My learning summary

Today I practised navigating directories, inspecting files, searching log entries, extracting columns, counting repeated values, and sorting CSV data.

I learned how to combine Linux commands using pipes and how to create and execute a Bash script.

I also learned the difference between ordinary shell commands and Colab-specific commands. In Colab, I use `!` before shell commands, `%cd` to change directories, and `%%writefile` to create or update a file.

One important lesson was that a command can run without an error but still produce an incorrect result if the selected field or search pattern is not precise. I learned to inspect the output and correct the command when needed.
