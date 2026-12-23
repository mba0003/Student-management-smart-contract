// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract StudentManagement {
    address public immutable owner;
    uint256 public totalStudents;

    struct Student {
        uint256 id;
        string name;
        uint256 age;
        string department;
        bool isActive;
    }

    mapping(uint256 => Student) private students;
    mapping(uint256 => bool) private studentExists;

    event StudentAdded(uint256 indexed id, string name, string department);
    event StudentUpdated(uint256 indexed id, string name, uint256 age, string department);
    event StudentRemoved(uint256 indexed id);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can perform this action");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function addStudent(
        uint256 _id,
        string memory _name,
        uint256 _age,
        string memory _department
    ) public onlyOwner {
        require(!studentExists[_id], "Student already exists");
        require(bytes(_name).length > 0, "Name cannot be empty");
        require(bytes(_department).length > 0, "Department cannot be empty");
        require(_age >= 16 && _age <= 100, "Invalid age");

        students[_id] = Student({
            id: _id,
            name: _name,
            age: _age,
            department: _department,
            isActive: true
        });

        studentExists[_id] = true;
        totalStudents += 1;

        emit StudentAdded(_id, _name, _department);
    }

    function updateStudent(
        uint256 _id,
        string memory _name,
        uint256 _age,
        string memory _department
    ) public onlyOwner {
        require(studentExists[_id] && students[_id].isActive, "Active student does not exist");
        require(bytes(_name).length > 0, "Name cannot be empty");
        require(bytes(_department).length > 0, "Department cannot be empty");
        require(_age >= 16 && _age <= 100, "Invalid age");

        Student storage s = students[_id];
        s.name = _name;
        s.age = _age;
        s.department = _department;

        emit StudentUpdated(_id, _name, _age, _department);
    }

    function removeStudent(uint256 _id) public onlyOwner {
        require(studentExists[_id] && students[_id].isActive, "Active student does not exist");

        students[_id].isActive = false;
        totalStudents -= 1;

        emit StudentRemoved(_id);
    }

    function getStudent(uint256 _id)
        public
        view
        returns (
            uint256 id,
            string memory name,
            uint256 age,
            string memory department,
            bool isActive
        )
    {
        require(studentExists[_id], "Student does not exist");
        Student memory s = students[_id];
        return (s.id, s.name, s.age, s.department, s.isActive);
    }
}
