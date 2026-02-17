<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: access");
header("Access-Control-Allow-Methods: POST");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require 'connection.php';

if(isset($_POST['name']))
{

     $name=$_POST['name'];  
     $O=$_POST['O'];  
     $S=$_POST['S'];  

     $query="SELECT books.BookID , books.Title , books.StockQuantity, books.description , authors.author_name , books.ImageURL As images ,books.Price , books.CategoryID , category.name FROM books LEFT JOIN category ON 
                  books.CategoryID = category.id LEFT JOIN authors ON books.AuthorID = authors.id WHERE CategoryID IN (SELECT id FROM category WHERE category.name LIKE '%$name%') LIMIT $O , $S";

   
     $cmd = mysqli_query($conn,$query);      
     $json_array=array();    
     while($row=mysqli_fetch_assoc($cmd))
     {
      $json_array[]=$row;
     }
   
     $output=json_encode(['books'=>$json_array]);    
     echo $output;
}
else
{
   echo json_encode(["success"=>0,"msg"=>"Please fill all the required fields!"]);
}

?>