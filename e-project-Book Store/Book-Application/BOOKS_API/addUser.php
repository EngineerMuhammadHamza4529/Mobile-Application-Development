<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: access");
header("Access-Control-Allow-Methods: POST");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require 'connection.php';

if(isset($_POST['first_name']))
{
     $first_name=$_POST['first_name'];  
     $last_name=$_POST['last_name'];  
     $email=$_POST['email'];  
     $phone=$_POST['phone'];  
     $address=$_POST['address'];  
     $pass=$_POST['password'];  
     $gender=$_POST['gender'];  

    $query="INSERT INTO `customers` (`CustomerID`, `Name`, `Email`, `Phone`, `Address`, `ImageURL`, `Role`, `password`, `Gender`) VALUES (NULL, '$first_name . $last_name', '$email', '$phone', '$address', NULL, 'user', '$pass', '$gender')";

    

    $cmd = mysqli_query($conn,$query);    
    // $cmd->bind_param('sss' , $name , $email , $phone , $address , $zip_code);  
    if($cmd)
    {
       $last_id = mysqli_insert_id($conn);    
       echo json_encode(["success"=>1,"msg"=>"User Inserted.","id"=>$last_id]);
    }
    else
    {
      echo json_encode(["success"=>0,"msg"=>"User Not Inserted!"]);
    }
}
else
{
   echo json_encode(["success"=>0,"msg"=>"Please fill all the required fields!"]);
}

?>