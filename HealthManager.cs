using Godot;
using System;

public partial class HealthManager : Node
{
    [Export] public int MaxHealth = 100;
    private int _currentHealth;

    public override void _Ready()
    {
        _currentHealth = MaxHealth;
    }

    public void TakeDamage(int damage)
    {
        _currentHealth -= damage;
        GD.Print($"Health: {_currentHealth}");
        
        if(_currentHealth <= 0)
        {
            Die();
        }
    }

    public void Die()
    {
        GD.Print("Death!!!");
        
        Node parent = GetParent();
        parent.QueueFree();
    }
} 
