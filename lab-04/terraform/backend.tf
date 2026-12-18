# Address and token come from the pipeline at init, so the file holds no login
# and no secret. The verbs stay here: the server answers 405 to LOCK/UNLOCK.
terraform {
  backend "http" {
    lock_method    = "POST"
    unlock_method  = "DELETE"
    retry_wait_min = 5
  }
}
