# Export Attachments
The `export-attachments.js` script can be used to export attachments over a
specified date range and with various other configurations. It uses the default AWS profile in `~/.aws/credentials` and the default config in `~/.aws/config` for queries.
## Usage
Ensure that `npm` and `node.js` are installed on your local machine, then enter the `techops/tools/attachments`
directory and type
```
npm i
node export-attachments.js --help
```
to display the following options for the script:
```
Usage: export-attachments [OPTIONS]...

Options:
  -v, --version             output the version number
  -e, --env <value>         environment (choices: "dev", "stage", "prod")
  -p, --product <value>     product (choices: "100", "300")
  -i, --company-id <value>  account company id
  -o, --output-file <file>  zip file output name
  -l, --level <value>       group by level - higher number is more subdirectories (choices: "0", "1", "2")
  -s, --start-date <date>   (optional) start date in the form MM-DD-YYYY
  -f, --finish-date <date>  (optional) finish date in the form MM-DD-YYYY
  -r, --regex <pattern>     (optional) regex to export files by certain criteria (e.g., ".*.pdf")
  -b, --verbose <level>     (optional) level of verbosity in log messages (0 is most verbose, 5 is least) (choices: "0", "1", "2", "3", "4", "5", default: "2")
  -a, --askOptional         when the script is run, ask for input of optional parameters (start & finish dates, regex, and verbose)
  -h, --help                display help for command
```
_Note: The script will prompt the user for the required options not specified on the command line during runtime, and will prompt for optional parameters if the `-a|--askOptional` flag is supplied on the command line._

Run the program with
```
node export-attachments.js [OPTIONS]
```

### Level option
- 0: All attachments appear in the same directory
- 1: Attachments appear in folders by month (and year if applicable)
- 2: Attachments appear in folders by month and day (and year if applicable)