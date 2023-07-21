// Load the SDK and any functions needed for JavaScript
import { S3Client, 
    ListBucketsCommand 
} from '@aws-sdk/client-s3';

import promptSync from 'prompt-sync';

import { fileURLToPath } from "url";

const prompt = promptSync();
const TERMINAL_WIDTH = 80

function logMessageWithStars(message) {
    process.stdout.write("\n");
    logStars(TERMINAL_WIDTH);
    let left_stars = Math.floor((TERMINAL_WIDTH - message.length - 2) / 2);
    let right_stars = Math.floor((TERMINAL_WIDTH - message.length)) % 2 == 1 ? left_stars + 1 : left_stars;
    logStars(left_stars, false);
    process.stdout.write(" " + message + " ");
    logStars(right_stars);
    logStars(TERMINAL_WIDTH);
    process.stdout.write("\n");
}

function logStars(numStars, newLine = true) {
    for (var i = 0; i < numStars; i++) {
        process.stdout.write("*");
    }
    if (newLine) {
        process.stdout.write("\n")
    }
}

function main() {
    console.log("called main");
    const name = prompt("What is your name?");
    logMessageWithStars(`Hey there ${name}`);
}

// Create S3 service object
const s3 = new S3Client({ region: "us-east-1" });

// Call S3 to list the buckets
try {
    const listBucketsCommand = new ListBucketsCommand({})
    const buckets = await s3.send(listBucketsCommand);
    console.log("Success. Buckets are:")
    console.log(buckets)
} catch(err) {
    console.log("Error: " + err)
}

// Equivalent to if __name__ == "__main__" in js es6
if (process.argv[1] === fileURLToPath(import.meta.url)) {
    main()
}