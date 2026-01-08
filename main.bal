import ballerina/io;

int value;
final string name;

function init() returns error? {
	value = 5;
	name = "James";

	if value > 3 {
		// The initialization will fail with this error message.
		return error("Value should less than 3");
	}
}

public function main() {
io:println("Hello, World!");
}
